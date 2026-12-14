for nm in ["L3(13)","L3(16)","L4(4)","L4(5)","U4(4)","U6(2)"] do
  t := CharacterTable(nm);
  if t = fail then AppendTo(OUTFILE, nm, " no table\n"); continue; fi;
  m := ComputedClassFusions(t);
  if HasMaxes(t) then mx := Maxes(t); else mx := fail; fi;
  AppendTo(OUTFILE, nm, " |S|=", Size(t), " Maxes: ", mx, "\n");
  if mx <> fail then
    for x in mx do
      tt := CharacterTable(x);
      if tt = fail then AppendTo(OUTFILE, "  ", x, " no table\n"); else
        AppendTo(OUTFILE, "  ", x, "\t", Size(tt), "\t", Size(t)/Size(tt), "\n"); fi;
    od;
  fi;
  AppendTo(OUTFILE, "  tom: ", TableOfMarks(nm) <> fail, "\n");
od;
AppendTo(OUTFILE,"DONE\n");
