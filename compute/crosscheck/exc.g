# Maximal subgroups of small exceptional groups from the character table library (ATLAS data).
LoadPackage("ctbllib");
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
for nm in ["Sz(8)", "Sz(32)", "G2(3)", "G2(4)", "G2(5)", "R(27)", "3D4(2)", "3D4(3)", "F4(2)", "2F4(2)'", "2F4(8)", "E6(2)", "2E6(2)", "E7(2)"] do
  t := CharacterTable(nm);
  if t = fail then Lg("X\t", nm, "\tno table");
  elif not HasMaxes(t) then Lg("X\t", nm, "\t", Size(t), "\tno complete list of maximal subgroups");
  else
    ords := List(Maxes(t), m -> Size(CharacterTable(m)));
    JB := Sum(Set(ords), m -> Sigma(m)) / Size(t);
    Lg("X\t", nm, "\t", Size(t), "\t", Length(ords), "\t", Length(Set(ords)), "\t", Size(t) / Maximum(ords), "\t",
       Float(JB), "\t", SortedList(ords));
  fi;
od;
Lg("DONE");
