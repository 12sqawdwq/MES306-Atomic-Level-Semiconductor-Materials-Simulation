#!/bin/bash
#SBATCH --job-name=mes306_proj
#SBATCH --partition=cpu8358
#SBATCH --qos=26cores
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=01:00:00
#SBATCH --output=hpc_%j.log

# Full test with Python: control tables, grid refinement, then run_all.sh and an
# independent check of its tables. run_all.sh alone gives the report's results.
set -euo pipefail
if [[ ${1:-} == --local ]]; then
  cd "$(dirname "$0")"
  export OMP_NUM_THREADS=${OMP_NUM_THREADS:-$(nproc)}
  mkdir -p ../runs
  run=$(mktemp -d "$(dirname "$PWD")/runs/local-XXXXXX")
else
  cd "${SLURM_SUBMIT_DIR:?Submit from Project/code, or use --local on another machine}"
  export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK:?Missing CPU allocation}
  mkdir -p ../runs
  run="$(dirname "$PWD")/runs/${SLURM_JOB_ID:?Missing Slurm job ID}"
  mkdir "$run"
fi

# Fail before the long runs rather than after them.
python3 -c 'import numpy' || { echo "python3 needs NumPy; install it or put an environment that has it first in PATH" >&2; exit 1; }

# Preserve the inputs' relative ../data paths without touching the baseline.
project=$(dirname "$PWD")
echo "Run directory: $run"
trap 'echo "FAIL: see run.log" > "$run/summary.md"' ERR
exec > >(tee "$run/run.log") 2>&1
mkdir "$run/code" "$run/data"
cp build.sh run_all.sh *.f90 *.nml "$run/code/"
cd "$run/code"
echo "$(gfortran -dumpfullversion), $OMP_NUM_THREADS OpenMP threads, LAPACK"
USE_LAPACK=1 bash build.sh
for input in input_pristine.nml input_gap1.0.nml; do
  echo "Running $input"
  ./tb_transport "$input"
done
python3 "$project/tools/compare_baseline.py" "$run/data" > "$run/comparison.csv"
PYTHONIOENCODING=utf-8 python3 "$project/tools/check_convergence.py" | tee "$run/summary.md"
# The study inverts only 4x4 matrices, where LAPACK call overhead dominates, so it
# uses the internal inverse. SLURM_SUBMIT_DIR would point it at the original folder.
env -u SLURM_SUBMIT_DIR bash run_all.sh "$run/study"
python3 "$project/tools/check_study.py" "$run/study" | tee -a "$run/summary.md"
