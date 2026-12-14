#!/bin/bash
#SBATCH --job-name=hs2_task2
#SBATCH --time=72:00:00
#SBATCH --mem=48G
#SBATCH --cpus-per-task=1
#SBATCH --array=1-97
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2/simple/logs/task2_%a.out
# Task 2: T(G) for every almost simple G with socle S, |S| <= 10^7;
# one array task per S.
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2/simple
mkdir -p $W/results
PRE=$(mktemp /tmp/hs2pre_XXXXXX.g)
echo "WORKDIR := \"$W\"; OUTDIR := \"$W/results\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID;" > $PRE
$W/gapsh/gap.sh -A -q -o 46g $PRE $W/task2.g < /dev/null
rm -f $PRE
