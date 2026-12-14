# What does ClassicalMaximals offer, and are sizes immediate?
LoadPackage("ClassicalMaximals");
Print("version ", InstalledPackageVersion("ClassicalMaximals"), "\n");
for t in ["L", "U", "S", "O", "O+", "O-"] do
  for nq in [[2,16],[3,4],[4,3],[6,3],[7,3],[8,2],[8,3],[12,2],[12,7]] do
    r := CALL_WITH_CATCH(ClassicalMaximalsGeneric, [t, nq[1], nq[2]]);
    if r[1] = true then
      t0 := Runtime();
      sz := List(r[2], Size);
      Print(t, nq, " classes ", Length(r[2]), " sizes ", sz{[1..Minimum(3,Length(sz))]}, " ms ", Runtime()-t0, " field ", DefaultFieldOfMatrixGroup(r[2][1]), "\n");
    else
      Print(t, nq, " FAIL ", r[2], "\n");
    fi;
  od;
od;
