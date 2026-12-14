# GAP's own maximal subgroups and automorphism group for small simple classical groups.
# Independent of ClassicalMaximals. GROUPS is a list of [type, n, q].
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
Mk := function(t, n, q)
  if t = "L" then return PSL(n, q); elif t = "U" then return PSU(n, q); elif t = "S" then return PSp(n, q);
  elif t = "O" then return POmega(0, n, q); elif t = "O+" then return POmega(1, n, q);
  else return POmega(-1, n, q); fi;
end;
DoOne := function(t, n, q)
  local t0, S, Ms, ords, out, A;
  t0 := Runtime();
  S := Mk(t, n, q);
  Ms := MaximalSubgroupClassReps(S);
  ords := List(Ms, Size);
  Lg("M\t", t, "\t", n, "\t", q, "\t", Size(S), "\t", Length(Ms), "\t", Length(Set(ords)), "\t",
     Size(S) / Maximum(ords), "\t", Runtime() - t0, "\t", SortedList(ords));
  A := AutomorphismGroup(S);
  Lg("A\t", t, "\t", n, "\t", q, "\t", Size(A) / Size(S), "\t", Runtime() - t0);
end;
for g in GROUPS do
  r := CALL_WITH_CATCH(DoOne, g);
  if r[1] <> true then Lg("FAIL\t", g[1], "\t", g[2], "\t", g[3], "\t", r[2]); fi;
od;
Lg("DONE");
