#!/bin/bash
set -euo pipefail

# CHTC launches this script INSIDE the container specified in part_b.sub.
# Each job handles one population and all three sample sizes (3,000 fits).
# After all jobs finish, run on the submit server: bash run_job.sh combine
container_path=/home/ehuffaker/capstone_simulation/latentvariable_across_24cond_parallel/latentvariable_across_24cond_parallel.sif
package_archive=part_b_Rlibs.tar.gz

export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1

prepare_libraries() {
  if [[ ! -r "$package_archive" ]]; then
    printf 'Missing %s. Copy your existing CHTC R-library archive into this folder.\n' "$package_archive" >&2
    exit 1
  fi
  mkdir -p job_R_libs
  tar --no-same-owner -xzf "$package_archive" -C job_R_libs
  lavaan_dir=$(find "$PWD/job_R_libs" -type d -name lavaan -print -quit)
  if [[ -z "$lavaan_dir" ]]; then
    printf 'The R-library archive does not contain a lavaan package directory.\n' >&2
    exit 1
  fi
  R_LIBS_USER=$(dirname "$lavaan_dir")
  export R_LIBS_USER
}

if [[ ${1:-} == combine ]]; then
  # This only combines completed output; it does not rerun model fits.
  for ((job_number=0; job_number<160; job_number++)); do
    result_file="result_${job_number}.tar.gz"
    if [[ ! -r "$result_file" ]]; then
      printf 'Missing %s. Wait for every simulation job to finish.\n' "$result_file" >&2
      exit 1
    fi
    tar -xzf "$result_file"
  done
  prepare_libraries
  apptainer exec --bind "$PWD:$PWD" --pwd "$PWD" "$container_path" \
    env "R_LIBS_USER=$R_LIBS_USER" Rscript Part_B_480.R combine
  exit 0
fi

process_id=${1:?Pass the HTCondor Process number (0..159).}
if [[ ! "$process_id" =~ ^[0-9]+$ ]] || ((process_id>159)); then
  printf 'The Process number must be from 0 through 159.\n' >&2
  exit 1
fi
population_id=$((process_id+1))
archive="result_${process_id}.tar.gz"
mkdir -p part_b_480
job_status_file="part_b_480/job_status_${process_id}.txt"
printf 'process=%s\npopulation=%s\n' "$process_id" "$population_id" > "$job_status_file"
finish_job() {
  job_exit=$?
  printf 'exit_code=%s\n' "$job_exit" >> "$job_status_file"
  tar -czf "$archive" part_b_480
  return "$job_exit"
}
trap finish_job EXIT

prepare_libraries
Rscript -e 'library(lavaan); cat("R:", R.version.string, "\nlavaan:", as.character(packageVersion("lavaan")), "\n")'

if [[ ${2:-} == check ]]; then
  Rscript -e 'source("Part_B_480.R"); stopifnot(nrow(population_settings)==160L); cat("CHTC_CHECK_OK: lavaan loaded and the simulation script parsed. No simulations were started.\n")'
else
  printf 'Starting population %s of 160: N=50, 100, 200; 1000 simulations per N.\n' "$population_id"
  Rscript Part_B_480.R "$population_id"
fi
