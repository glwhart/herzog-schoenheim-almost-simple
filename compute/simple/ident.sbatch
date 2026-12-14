#!/bin/bash
#SBATCH --job-name=hs_ident
#SBATCH --time=00:20:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=4G
#SBATCH --output=$HOME/hs/simple/ident-%j.out
cd ~/hs/simple; source ../env.sh; rm -f ident.out
julia --project=../env run.jl ident.g 0 0 x
