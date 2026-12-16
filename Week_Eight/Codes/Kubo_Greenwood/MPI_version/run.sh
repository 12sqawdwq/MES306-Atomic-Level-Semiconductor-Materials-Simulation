#!/bin/bash
#SBATCH --job-name=examination
#SBATCH --partition=cpu8358
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=3
#SBATCH --cpus-per-task=1
#SBATCH --qos=26cores
#SBATCH --output=%j.out
#SBATCH --error=%j.error

module purge
module load netcdf-fortran/4.6.0-gcc-8.5.0-zscz7o6
module load netlib-lapack/3.11.0-gcc-8.5.0-r63wfp7
module load openmpi/4.1.5-gcc-8.5.0-i3c52gf

export OMP_NUM_THREADS=1

srun --ntasks=6 --cpus-per-task=1 ./MPI_TIGHTBINDINGFORGRAPHENE
