#!/bin/bash
#SBATCH --job-name=mes306_proj
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --time=02:00:00
#SBATCH --output=hpc_%j.log

set -e
export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK:-16}

echo "Running on $(hostname) with OMP_NUM_THREADS=$OMP_NUM_THREADS"
# Example:
# USE_LAPACK=1 bash build.sh
# ./tb_transport input_pristine.nml
