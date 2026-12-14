#!/bin/bash
#SBATCH --job-name=hs_simple_rest
#SBATCH --time=04:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --array=0-5
#SBATCH --output=$HOME/hs/simple/rest-%A_%a.out
cd ~/hs/simple; source ../env.sh
R=(46:58 59:66 67:73 74:80 81:87 88:97)
IFS=: read LO HI <<< "${R[$SLURM_ARRAY_TASK_ID]}"
julia --project=../env run.jl main2.g $LO $HI resB_$LO.tsv
