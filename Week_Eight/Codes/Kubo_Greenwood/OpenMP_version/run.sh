#!/bin/bash
#SBATCH --job-name=examination
#SBATCH --partition=cpu8358
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --qos=26cores
#SBATCH --output=%j.out
#SBATCH --error=%j.error

module purge
module load netcdf-fortran/4.6.0-gcc-8.5.0-zscz7o6
module load netlib-lapack/3.11.0-gcc-8.5.0-r63wfp7
module load openmpi/4.1.5-gcc-8.5.0-i3c52gf

export OMP_NUM_THREADS=2,2
export OMP_MAX_ACTIVE_LEVELS=2
export OMP_NESTED=true
export OMP_DYNAMIC=false

export OMP_PLACES=cores
export OMP_PROC_BIND=spread,close

srun --ntasks=1 --cpus-per-task=4 ./OpenMP_TIGHTBINDINGFORGRAPHENE
