#!/bin/bash
#SBATCH --job-name=hs_simple_test
#SBATCH --time=00:30:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/simple/test-%j.out
cd ~/hs/simple; source ../env.sh
julia --project=../env run.jl main.g 1 20 res_test.tsv
