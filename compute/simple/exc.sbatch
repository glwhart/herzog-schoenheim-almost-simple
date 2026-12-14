#!/bin/bash
#SBATCH --job-name=hs_exc
#SBATCH --time=01:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/simple/exc-%j.out
cd ~/hs/simple; source ../env.sh
rm -f exc.tsv
julia --project=../env run.jl exc.g 0 0 exc.tsv
