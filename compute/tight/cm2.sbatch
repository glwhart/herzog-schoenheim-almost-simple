#!/bin/bash
#SBATCH --job-name=tight_cm2
#SBATCH --time=02:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=24G
#SBATCH --array=0-3
#SBATCH --output=$HOME/hs/tight/cm2-%A_%a.out
cd ~/hs/tight; source ../env.sh
C=(L4_7 L4_8 L9_2 L9_2)
D=(2 2 1 0)
julia --project=../env run.jl tight_cm.g cm2_${C[$SLURM_ARRAY_TASK_ID]}_d${D[$SLURM_ARRAY_TASK_ID]}.txt ${C[$SLURM_ARRAY_TASK_ID]} ${D[$SLURM_ARRAY_TASK_ID]}
