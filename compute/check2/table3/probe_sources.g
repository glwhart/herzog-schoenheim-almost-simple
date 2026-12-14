# Login-node query (no computation): which groups have maxes in CTblLib and
# straight-line programs for all maxes in AtlasRep.
SetUserPreference("AtlasRep", "AtlasRepDataDirectory",
  "/nobackup/autodelete/usr/$USER/hs_check2_table3/atlasdata/");
SetUserPreference("AtlasRep", "AtlasRepAccessRemoteFiles", true);
LoadPackage("atlasrep" : OnlyNeeded);
LoadPackage("ctbllib" : OnlyNeeded);
names := [ "L3(8)", "L3(9)", "L3(11)", "L3(13)", "L3(16)", "L4(4)", "L4(5)",
  "L5(3)", "L5(4)", "L6(2)", "L6(3)", "L6(4)", "L7(2)", "L8(2)", "O8+(2)",
  "O8+(3)", "O8-(2)", "S8(2)", "U4(4)", "U6(2)", "L4(7)", "L4(8)", "L9(2)",
  "O7(3)", "S6(3)", "U5(2)", "S4(7)", "S4(8)", "L4(4)", "S6(4)", "O8-(3)", "O7(2)" ];
for nm in names do
  t := CharacterTable(nm);
  inf := AtlasRepInfoRecord(nm);
  if inf = fail then a := "no AtlasRep record";
  elif not IsBound(inf.nrMaxes) then a := "AtlasRep: nrMaxes unknown";
  else
    if IsBound(inf.slpMaxes) then a := [inf.nrMaxes, inf.slpMaxes[1]];
    else a := [inf.nrMaxes, "no slp"]; fi;
  fi;
  if t = fail then c := "no table";
  elif HasMaxes(t) then c := Length(Maxes(t));
  else c := "table, no maxes"; fi;
  Print(nm, " | CTblLib maxes: ", c, " | AtlasRep: ", a, "\n");
od;
QUIT;
