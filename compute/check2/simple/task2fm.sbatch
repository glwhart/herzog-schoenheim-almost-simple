#!/bin/bash
#SBATCH --job-name=hs2_t2fm
#SBATCH --time=72:00:00
#SBATCH --mem=48G
#SBATCH --cpus-per-task=1
#SBATCH --array=1-97
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2/simple/logs/task2fm_%a.out
# Task 2 with the subgroups of S taken from the subgroup classes of its
# maximal subgroups (SUBS_FROM_MAXES), for groups whose full lattice is slow,
# and as a check on the lattice route where both finish.
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2/simple
mkdir -p $W/results_fm
PRE=$(mktemp /tmp/hs2pre_XXXXXX.g)
echo "WORKDIR := \"$W\"; OUTDIR := \"$W/results_fm\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID; SUBS_FROM_MAXES := true;" > $PRE
$W/gapsh/gap.sh -A -q -o 46g $PRE $W/task2.g < /dev/null
rm -f $PRE
