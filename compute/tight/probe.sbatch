#!/bin/bash
#SBATCH --job-name=tight_probe
#SBATCH --time=00:30:00
#SBATCH --ntasks=1 --cpus-per-task=1 --mem=8G
#SBATCH --output=$HOME/hs/tight/probe-%j.out
cd ~/hs/tight; source ../env.sh
julia --project=../env run.jl tight_probe.g
