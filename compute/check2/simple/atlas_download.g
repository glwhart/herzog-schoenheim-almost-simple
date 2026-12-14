#############################################################################
##
##  atlas_download.g -- run once on the LOGIN node (compute nodes have no
##  internet): downloads the AtlasRep files that lib.g needs (standard
##  generators and the straight-line programs for all maximal subgroups of
##  M23, M24, J3, HS, McL and G2(3)) into our own data directory.  No
##  computation is done here.
##
##    cd /nobackup/autodelete/usr/$USER/hs_check2/simple
##    source ~/hs/env.sh
##    mkdir -p atlasdata/{datagens,dataword,dataext}
##    ./gapsh/gap.sh -A -q atlas_download.g < /dev/null
##
#############################################################################
dir := "/nobackup/autodelete/usr/$USER/hs_check2/simple/atlasdata/";
SetUserPreference("AtlasRep", "AtlasRepDataDirectory", dir);
SetUserPreference("AtlasRep", "AtlasRepAccessRemoteFiles", true);
LoadPackage("atlasrep" : OnlyNeeded);
for name in [ "M23", "M24", "J3", "HS", "McL", "G2(3)" ] do
  if name = "G2(3)" then
    G := AtlasGroup(name, Dimension, 7, Ring, GF(3));   # no permutation rep stored
  else
    G := AtlasGroup(name, IsPermGroup, true);
  fi;
  inf := AtlasRepInfoRecord(name);
  Print(name, " nrMaxes ", inf.nrMaxes, " slpMaxes ", inf.slpMaxes[1], "\n");
  for i in [1..inf.nrMaxes] do
    M := AtlasSubgroup(G, i);
    Print("  max ", i, " ok ", M <> fail, "\n");
  od;
od;
QUIT;
