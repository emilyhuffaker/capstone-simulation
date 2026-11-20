#!/bin/bash
set -euo pipefail
tar -xzf part_b_Rlibs.tar.gz
export R_LIBS_USER="$PWD/r_libs"
export OMP_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1
export MKL_NUM_THREADS=1
exec Rscript --vanilla part_b_run.R "$@"
