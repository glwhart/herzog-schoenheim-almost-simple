#!/bin/bash
#SBATCH --job-name=tight_ct
#SBATCH --time=00:20:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=4G
#SBATCH --output=$HOME/hs/tight/ct-%j.out
cd ~/hs/tight; source ../env.sh
julia --project=../env run.jl ct.g out_ct.txt X
