#!/bin/bash
#SBATCH --job-name=hs2_probe3
#SBATCH --time=06:00:00
#SBATCH --mem=48G
#SBATCH --cpus-per-task=1
#SBATCH --array=0-11
#SBATCH --output=/nobackup/autodelete/usr/$USER/hs_check2/simple/logs/probe3_%a.out
# Full lattices of large simple groups (extra check of Task 1).
source ~/hs/env.sh
W=/nobackup/autodelete/usr/$USER/hs_check2/simple
cd $W
NAMES=("L2(64)" "L3(4)" "L2(125)" "M22" "L2(271)" "L2(243)" "L5(2)" "U3(8)" "L4(3)" "U4(3)" "G2(3)" "S4(5)")
g=${NAMES[$SLURM_ARRAY_TASK_ID]}
echo "PROBE_NAME := \"$g\";" > /tmp/pre_$$.g
$W/gapsh/gap.sh -A -q -o 46g /tmp/pre_$$.g $W/lattice_check.g < /dev/null
