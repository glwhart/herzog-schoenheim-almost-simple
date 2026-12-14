#!/bin/bash
#SBATCH --job-name=tight_cm3
#SBATCH --time=02:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=24G
#SBATCH --array=0-1
#SBATCH --output=$HOME/hs/tight/cm3-%A_%a.out
cd ~/hs/tight; source ../env.sh
C=(L4_7 L4_8)
D=(1 1)
julia --project=../env run.jl tight_cm.g cm3_${C[$SLURM_ARRAY_TASK_ID]}_d${D[$SLURM_ARRAY_TASK_ID]}.txt ${C[$SLURM_ARRAY_TASK_ID]} ${D[$SLURM_ARRAY_TASK_ID]}
