#!/bin/bash
#SBATCH --job-name=hs_exc2
#SBATCH --time=02:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/simple/exc2-%j.out
cd ~/hs/simple; source ../env.sh
rm -f exc2.tsv
julia --project=../env run.jl exc2.g 0 0 exc2.tsv
