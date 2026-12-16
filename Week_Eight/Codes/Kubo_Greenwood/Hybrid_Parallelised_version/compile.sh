#!/bin/bash
#SBATCH --job-name=SOT_compile
#SBATCH --partition=cpu8358
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --qos=26cores
#SBATCH --time=00:05:00
#SBATCH --output=%j_compile.out
#SBATCH --error=%j_compile.error
#SBATCH --mail-type=END,FAIL

module purge
module load netcdf-fortran/4.6.0-gcc-8.5.0-zscz7o6
module load netlib-lapack/3.11.0-gcc-8.5.0-r63wfp7
module load openmpi/4.1.5-gcc-8.5.0-i3c52gf

LAPACK_LIB="/gpfs/spack/opt/linux-rocky8-icelake/gcc-8.5.0/netlib-lapack-3.11.0-r63wfp7u7ao47agcwi6ayecqkgm4qn77/lib64"

rm -f *.o *.mod sot

mpif90 -O3 -c HYBRID_TIGHTBINDINGFORGRAPHENE.f90 -fopenmp

mpif90 HYBRID_TIGHTBINDINGFORGRAPHENE.o -fopenmp \
       -L${LAPACK_LIB} -llapack -lblas \
       -Wl,-rpath,${LAPACK_LIB} \
       -o HYBRID_TIGHTBINDINGFORGRAPHENE
rm -f *.o *.mod
