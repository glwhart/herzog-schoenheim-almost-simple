#!/bin/bash
#SBATCH --job-name=hs2_t2chk
#SBATCH --time=12:00:00
#SBATCH --mem=48G
#SBATCH --cpus-per-task=1
#SBATCH --array=1-97
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2/simple/logs/task2check_%a.out
# Check of task 2: recompute the subgroup orders of each G with GAP's
# ExtendSubgroupsOfNormal and compare with OrdersViaNormal.
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2/simple
PRE=$(mktemp /tmp/hs2pre_XXXXXX.g)
echo "WORKDIR := \"$W\"; OUTDIR := \"$W/results\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID; CHECK_ONLY := true;" > $PRE
$W/gapsh/gap.sh -A -q -o 46g $PRE $W/task2.g < /dev/null
rm -f $PRE
