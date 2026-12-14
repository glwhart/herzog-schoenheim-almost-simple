#!/bin/bash
#SBATCH --job-name=hs2_task1
#SBATCH --time=24:00:00
#SBATCH --mem=24G
#SBATCH --cpus-per-task=1
#SBATCH --array=1-102
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2/simple/logs/task1_%a.out
# Task 1: Ind(S), J(S)-1 for the 97 simple groups of order <= 10^7 and
# M23, M24, J3, HS, McL; one array task per group.
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2/simple
mkdir -p $W/results
PRE=$(mktemp /tmp/hs2pre_XXXXXX.g)
echo "WORKDIR := \"$W\"; OUTDIR := \"$W/results\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID;" > $PRE
$W/gapsh/gap.sh -A -q -o 22g $PRE $W/task1.g < /dev/null
rm -f $PRE
