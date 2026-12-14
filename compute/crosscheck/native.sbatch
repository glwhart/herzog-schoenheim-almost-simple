#!/bin/bash
#SBATCH --job-name=hs_native
#SBATCH --time=12:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=32G
#SBATCH --array=1-10
#SBATCH --output=/home/%u/hs/crosscheck/logs/native-%A_%a.out
cd ~/hs/crosscheck; source ../env.sh
julia --project=../env run.jl native.g out/native_${SLURM_ARRAY_TASK_ID}.tsv "GROUPS := $(sed -n "${SLURM_ARRAY_TASK_ID}p" native_tasks.txt);"
