#!/bin/bash
#SBATCH --job-name=hs_menonlean
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=04:00:00
#SBATCH --output=/nobackup/autodelete/usr/%u/menon/build_%j.log
D=/nobackup/autodelete/usr/$USER/menon; E=/nobackup/autodelete/usr/$USER/cmt2
export ELAN_HOME=$E/elan PATH=$E/elan/bin:$PATH XDG_CACHE_HOME=$D/cache
cd $D || exit 1  # code and mathlib cache are fetched on the login node (compute nodes have no internet)
cd repo || exit 1; git checkout -q d701decf37c225a3e5326fade4bd92121b1f93d4 && git log -1 --format='commit %H' && git status --short
date; lean --version
echo "== build"; time lake build 2>&1 > $D/lakebuild.txt; echo "build exit $?"; tail -5 $D/lakebuild.txt
echo "== warnings or sorry outside Challenge.lean:"; grep -n -i 'sorry\|warning\|error' $D/lakebuild.txt | grep -v 'Challenge' | head -20
echo "== our restatement"; cp $D/MyCheck.lean . && lake env lean MyCheck.lean && echo OURCHECK_OK || { echo "plain file failed; module variant:"; cp $D/MyCheckM.lean . && lake env lean MyCheckM.lean && echo OURCHECK_OK; }
echo "== leanchecker"; if lake env which leanchecker >/dev/null 2>&1; then lake env leanchecker Solution 2>&1 | tail -5; echo "leanchecker exit $?"; else echo "no leanchecker in this toolchain"; fi
date
