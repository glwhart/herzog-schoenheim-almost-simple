#!/bin/bash
#SBATCH --job-name=hs_spor
#SBATCH --time=00:30:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/simple/spor-%j.out
cd ~/hs/simple; source ../env.sh; rm -f res_spor.tsv
julia --project=../env run.jl spor.g 0 0 x
