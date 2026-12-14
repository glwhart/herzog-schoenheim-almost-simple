#!/bin/bash
#SBATCH --job-name=hs_exc
#SBATCH --time=01:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --output=/home/%u/hs/crosscheck/logs/exc-%j.out
cd ~/hs/crosscheck; source ../env.sh
julia --project=../env run.jl exc.g out/exc.tsv "X := 0;"
