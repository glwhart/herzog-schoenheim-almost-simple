#!/bin/bash
#SBATCH --job-name=tight_cm0
#SBATCH --time=01:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --array=0-1
#SBATCH --output=$HOME/hs/tight/cm0-%A_%a.out
cd ~/hs/tight; source ../env.sh
C=(U4_4 U6_2)
julia --project=../env run.jl tight_cm.g cm0_${C[$SLURM_ARRAY_TASK_ID]}.txt ${C[$SLURM_ARRAY_TASK_ID]} 0
