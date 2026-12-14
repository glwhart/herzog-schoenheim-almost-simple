#!/bin/bash
#SBATCH --job-name=hs2t3_out_formula
#SBATCH --time=00:30:00
#SBATCH --mem=4G
#SBATCH --cpus-per-task=1
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2_table3/logs/out_formula_%a.out
# Table 3 check, out_formula.g: out_formula.g
# (submit with --array=...).
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2_table3
cd $W
PRE=$(mktemp /tmp/hs2t3_XXXXXX.g)
echo "T3SRC := \"$W\"; OUTDIR := \"$W/results\"; TASK_INDEX := $SLURM_ARRAY_TASK_ID;" > $PRE
$W/gapsh/gap.sh -A -q -o 3g $PRE $W/out_formula.g < /dev/null
rm -f $PRE
