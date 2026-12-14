LoadPackage("ClassicalMaximals");
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
Ms := ClassicalMaximalsGeneric("U", 3, 8);
for M in Ms do
  H := Group(GeneratorsOfGroup(M));
  Lg("U3(8) claimed ", Size(M), "  recomputed ", Size(H));
od;
BreakOnError := false;
f := function() return List(ClassicalMaximalsGeneric("U", 3, 32), Size); end;
r := CALL_WITH_CATCH(f, []);
Lg("U3(32): ", r);
g := function() local S; S := PSL(2,149); return List(MaximalSubgroupClassReps(S), Size); end;
r := CALL_WITH_CATCH(g, []);
Lg("L2(149) maxes: ", r);
h := function() local S; S := PSL(2,149); return Size(AutomorphismGroup(S))/Size(S); end;
r := CALL_WITH_CATCH(h, []);
Lg("L2(149) out: ", r);
