#!/bin/bash
# Build script for MES306TC Assessment Project (local OpenMP or HPC LAPACK+OpenMP)
# Usage:
#   bash build.sh                 # local zero-dependency build with OpenMP
#   USE_LAPACK=1 bash build.sh    # HPC build linking netlib-lapack
set -e
cd "$(dirname "$0")"

# -cpp and -fopenmp are required; FFLAGS only tunes the build.
FFLAGS="-cpp -fopenmp ${FFLAGS:--O2 -Wall -Wextra}"
LIBS=""

if [ "${USE_LAPACK:-0}" = "1" ]; then
  command -v module >/dev/null 2>&1 || { [ -f /etc/profile ] && source /etc/profile >/dev/null 2>&1; } || true
  if command -v module >/dev/null 2>&1; then
    module purge
    module load netlib-lapack/3.11.0-gcc-8.5.0-r63wfp7
    LAPACK_DIR=/gpfs/spack/opt/linux-rocky8-icelake/gcc-8.5.0/netlib-lapack-3.11.0-r63wfp7u7ao47agcwi6ayecqkgm4qn77/lib64
    LIBS="-L$LAPACK_DIR -llapack -lblas -Wl,-rpath,$LAPACK_DIR"
  else
    LIBS="-llapack -lblas"
  fi
  FFLAGS="$FFLAGS -DUSE_LAPACK"
fi

SRC="tb_params.f90 tb_linalg.f90 tb_model.f90 tb_bands.f90 tb_kubo.f90 tb_negf.f90 tb_exact.f90 tb_study.f90 tb_claims.f90 main.f90"
for f in $SRC; do [ -f "$f" ] || { echo "Missing $f"; exit 1; }; done

gfortran $FFLAGS $SRC $LIBS -o tb_transport
rm -f *.mod
echo "Built $(pwd)/tb_transport"
