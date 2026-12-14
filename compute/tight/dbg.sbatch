#!/bin/bash
#SBATCH --job-name=tight_dbg
#SBATCH --time=00:10:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/tight/dbg-%j.out
cd ~/hs/tight; source ../env.sh
rm -f dbg.txt; julia --project=../env run.jl dbg.g dbg.txt X
