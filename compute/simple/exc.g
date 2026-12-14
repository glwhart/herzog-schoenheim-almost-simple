# Upper bounds (or exact values) for J(S) - 1 for the simple groups of order > 10^7 that the
# Garonzi-Margolis bound B1 does not settle for Theorem A (see ideas/05-almost-simple-all.md).
# Method: exact J from the table of marks when TomLib has it; otherwise
#   J(S) - 1 <= sum over classes of maximal subgroups M of UB(M)/[S:M],
# with UB(M) = exact J(M) (table of marks), or the same bound one level down (CTblLib maxes),
# or sigma(|M|)/|M|, whichever is available and smallest.
Read("ind.g");
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
LoadPackage("ctbllib"); LoadPackage("tomlib");
TOMNAMES := AllLibTomNames();
UB := function(name, depth)
  local t, n, best, s, M, mt;
  t := CharacterTable(name);
  if t = fail then return fail; fi;
  n := Size(t);
  best := Sigma(n)/n;
  if name in TOMNAMES then return [JofInd(IndFromTom(TableOfMarks(name))), "tom"]; fi;
  if depth > 0 and HasMaxes(t) then
    s := 1;
    for M in Maxes(t) do
      mt := UB(M, depth-1);
      if mt = fail then s := fail; break; fi;
      s := s + mt[1] / (n / Size(CharacterTable(M)));
    od;
    if s <> fail and s < best then return [s, "maxes"]; fi;
  fi;
  return [best, "sigma"];
end;
names := ["L3(8)","L3(9)","L3(11)","L3(13)","L3(16)","L4(4)","L4(5)","L5(3)","L5(4)",
          "L6(2)","L6(3)","L6(4)","L7(2)","L8(2)","O8+(2)","O8+(3)","O8-(2)","S8(2)"];
for nm in names do
  t := CharacterTable(nm);
  if t = fail then AppendTo(OUTFILE, nm, "\tNO_TABLE\n"); continue; fi;
  r := UB(nm, 2);
  AppendTo(OUTFILE, nm, "\t", Size(t), "\t", r[2], "\t", Fr(r[1]-1), "\t", Float(r[1]-1), "\thasMaxes=", HasMaxes(t), "\n");
  if HasMaxes(t) then
    for M in Maxes(t) do
      AppendTo(OUTFILE, "  max\t", M, "\t", Size(CharacterTable(M)), "\t", Size(t)/Size(CharacterTable(M)), "\n");
    od;
  fi;
od;
AppendTo(OUTFILE, "DONE\n");
