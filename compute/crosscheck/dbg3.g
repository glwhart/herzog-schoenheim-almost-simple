LoadPackage("ClassicalMaximals");
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
for nq in [[3,8,2],[3,27,3],[4,27,3],[3,32,2],[5,8,2],[3,125,5]] do
  f := function() return List(ClassicalMaximalsGeneric("U", nq[1], nq[2], [5]), Size); end;
  r := CALL_WITH_CATCH(f, []);
  Lg("U", nq{[1,2]}, " C5 orders ", r, "   |SU(n,q0)| = ", Size(SU(nq[1], nq[3])), "  |SL(n,q0)| = ", Size(SL(nq[1], nq[3])), "  centre of SU(n,q) = ", Gcd(nq[1], nq[2]+1));
od;
