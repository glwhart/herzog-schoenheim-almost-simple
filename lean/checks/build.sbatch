#!/bin/bash
#SBATCH --job-name=hs_ourlean
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=06:00:00
#SBATCH --output=/nobackup/autodelete/usr/%u/hslean/build_%j.log
D=/nobackup/autodelete/usr/$USER/hslean; E=/nobackup/autodelete/usr/$USER/cmt2
export ELAN_HOME=$E/elan PATH=$E/elan/bin:$PATH XDG_CACHE_HOME=$D/cache
cd $D/proj || exit 1
date; lean --version; sha1sum HsLean/*.lean
echo "== build"; time lake build > $D/lakebuild.txt 2>&1; echo "BUILD_EXIT $?"; tail -6 $D/lakebuild.txt
echo "== sorry, warnings, errors:"; grep -n -i -E "sorry|warning|error" $D/lakebuild.txt | head -20
echo "== axioms (from the #print axioms lines in each file)"; grep -A1 "depends on axioms" $D/lakebuild.txt | head -20
for m in HsLean.TheoremA HsLean.TailT1 HsLean.TailT2; do
  echo "== leanchecker --fresh $m"; ( time lake env leanchecker --fresh $m ) 2>&1 | tail -4; echo "LC_EXIT_$m ${PIPESTATUS[0]}"
done
date
