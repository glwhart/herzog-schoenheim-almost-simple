#!/bin/bash
#SBATCH --job-name=hs_cm
#SBATCH --time=06:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=24G
#SBATCH --array=1-35
#SBATCH --output=/home/%u/hs/crosscheck/logs/cm-%A_%a.out
cd ~/hs/crosscheck; source ../env.sh
L=$(sed -n "${SLURM_ARRAY_TASK_ID}p" cm_tasks.txt); set -- $L
julia --project=../env run.jl cm.g out/cm_${SLURM_ARRAY_TASK_ID}.tsv "TYPE := \"$1\"; DIM := $2; QLIST := $3;"
