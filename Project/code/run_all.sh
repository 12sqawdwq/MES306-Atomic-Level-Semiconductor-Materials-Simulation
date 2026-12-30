#!/bin/bash
#SBATCH --job-name=mes306_study
#SBATCH --partition=cpu8358
#SBATCH --qos=26cores
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=01:00:00
#SBATCH --output=study_%j.log
# Compute every table and number of the report. Needs only GNU Fortran.
#   bash run_all.sh [output directory, default ../runs/study]
#   sbatch run_all.sh          (from this directory, on the university cluster)
# OpenMP uses all cores unless OMP_NUM_THREADS is set.
set -euo pipefail
cd "${SLURM_SUBMIT_DIR:-$(dirname "$0")}"
if [ -n "${SLURM_CPUS_PER_TASK:-}" ]; then export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK; fi
mkdir -p "${1:-../runs/study}"
out=$(cd "${1:-../runs/study}" && pwd)

USE_LAPACK=0 bash build.sh
for task in study claims; do
  sed "s|'../data/study/'|'$out/'|" $task.nml > "$out/$task.nml"
done
./tb_transport "$out/study.nml"
./tb_transport "$out/claims.nml" | tee "$out/claims.txt"
