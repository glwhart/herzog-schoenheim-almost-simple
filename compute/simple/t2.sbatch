#!/bin/bash
#SBATCH --job-name=hs_simple_t2
#SBATCH --time=03:00:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=16G
#SBATCH --output=$HOME/hs/simple/t2-%j.out
cd ~/hs/simple; source ../env.sh
julia --project=../env run.jl main2.g 66 78 res_66.tsv
