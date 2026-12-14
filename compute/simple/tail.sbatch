#!/bin/bash
#SBATCH --job-name=hs_simple_tail
#SBATCH --time=04:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --array=89-97
#SBATCH --output=$HOME/hs/simple/tail-%A_%a.out
cd ~/hs/simple; source ../env.sh
julia --project=../env run.jl main2.g $SLURM_ARRAY_TASK_ID $SLURM_ARRAY_TASK_ID resB_$SLURM_ARRAY_TASK_ID.tsv
