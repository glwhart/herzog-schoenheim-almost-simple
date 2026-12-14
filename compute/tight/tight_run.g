Read("tight.g");
Lg := function(arg) local s; s := Concatenation(List(arg, String)); AppendTo(OUTFILE, s, "\n"); end;
DoCase := function(name, G0, need, depth)
  local G, Ms, M, n, tot, ub, t0, tM, lst, sMax;
  t0 := Runtime();
  G := Image(SmallerDegreePermutationRepresentation(G0));
  n := Size(G);
  Lg("CASE\t", name, "\t|S|=", n, "\tdegree=", NrMovedPoints(G));
  Ms := MaximalSubgroupClassReps(G);
  Lg("maxes found: ", Length(Ms), "  time ", Runtime()-t0, "ms");
  tot := 0;
  for M in Ms do
    tM := Runtime();
    ub := UB(M, depth);
    tot := tot + ub/(n/Size(M));
    Lg("  max\torder=", Size(M), "\tindex=", n/Size(M), "\tJ(M)<=", Fr(ub), "=", Float(ub), "\tsigma-bound=", Float(SigmaR(Size(M))), "\t", StructureDescription(M:short), "\t", Runtime()-tM, "ms");
  od;
  Lg("BOUND\t", name, "\tJ(S)-1<=", Fr(tot), "=", Float(tot), "\tneed<", need, "\t", Float(tot) < Float(need));
end;
cs := CASELIST;
if "L3_13" in cs then DoCase("L3(13)", PSL(3,13), 1/4, 2); fi;
if "L3_16" in cs then DoCase("L3(16)", PSL(3,16), 1/8, 2); fi;
if "L4_4"  in cs then DoCase("L4(4)",  PSL(4,4),  1/3, 2); fi;
if "L4_5"  in cs then DoCase("L4(5)",  PSL(4,5),  1/4, 2); fi;
if "U4_4"  in cs then DoCase("U4(4)",  PSU(4,4),  1/3, 2); fi;
if "U6_2"  in cs then DoCase("U6(2)",  PSU(6,2),  1/4, 2); fi;
Lg("DONE");
