#!/bin/bash
#SBATCH --job-name=hs2t3_bound
#SBATCH --time=24:00:00
#SBATCH --mem=48G
#SBATCH --cpus-per-task=1
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2_table3/logs/bound_%a.out
# Table 3 check, run_bound.g: one array task per group of tasks.g
# (submit with --array=...).
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2_table3
cd $W
PRE=$(mktemp /tmp/hs2t3_XXXXXX.g)
echo "T3SRC := \"$W\"; OUTDIR := \"$W/results\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID;" > $PRE
$W/gapsh/gap.sh -A -q -o 46g $PRE $W/run_bound.g < /dev/null
rm -f $PRE
