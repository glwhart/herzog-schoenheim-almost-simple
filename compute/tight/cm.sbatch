#!/bin/bash
#SBATCH --job-name=tight_cm
#SBATCH --time=02:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=24G
#SBATCH --array=0-5
#SBATCH --output=$HOME/hs/tight/cm-%A_%a.out
cd ~/hs/tight; source ../env.sh
C=(L3_16 L4_4 U4_4 U6_2 L3_13 L4_5)
julia --project=../env run.jl tight_cm.g cm_${C[$SLURM_ARRAY_TASK_ID]}.txt ${C[$SLURM_ARRAY_TASK_ID]}
