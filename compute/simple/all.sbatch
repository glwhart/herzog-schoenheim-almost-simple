#!/bin/bash
#SBATCH --job-name=hs_simple_all
#SBATCH --time=03:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --array=0-5
#SBATCH --output=$HOME/hs/simple/all-%A_%a.out
cd ~/hs/simple; source ../env.sh
R=(21:45 46:65 66:78 79:86 87:92 93:97)
IFS=: read LO HI <<< "${R[$SLURM_ARRAY_TASK_ID]}"
julia --project=../env run.jl main.g $LO $HI res_$LO.tsv
