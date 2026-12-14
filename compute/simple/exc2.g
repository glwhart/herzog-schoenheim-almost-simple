# Maximal subgroups of the remaining exceptions via the ClassicalMaximals package:
# for each (n,q), conjugacy class reps of maximal subgroups of SL(n,q) (ClassicalMaximals),
# image in PSL(n,q) via the action on 1-spaces; record order of the image and
# bound J(S) - 1 <= sum over classes of sigma(|M|)/(|M| [S:M]).
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
ok := LoadPackage("ClassicalMaximals");
AppendTo(OUTFILE, "ClassicalMaximals loaded: ", ok, "\n");
cases := [[3,13],[3,16],[4,4],[4,5],[5,3],[5,4],[6,3],[6,4],[8,2]];
for c in cases do
  n := c[1]; q := c[2];
  SL_ := SL(n, q);
  nS := Size(SL_) / Gcd(n, q-1);
  t0 := Runtime();
  Ms := ClassicalMaximalsGeneric("L", n, q);
  bound := 0;
  AppendTo(OUTFILE, "L", n, "(", q, ")\t|S|=", nS, "\tclasses=", Length(Ms), "\n");
  for M in Ms do
    # |image in PSL| = |M| / |M cap Z|, Z = scalars of SL; M contains Z here? compute directly
    sM := Size(M);
    z := Size(Intersection(M, Centre(SL_)));
    sMbar := sM / z;
    idx := nS / sMbar;
    bound := bound + Sigma(sMbar) / sMbar / idx;
    AppendTo(OUTFILE, "  max\t", sMbar, "\t", idx, "\t", Float(Sigma(sMbar)/sMbar), "\n");
  od;
  AppendTo(OUTFILE, "BOUND\tL", n, "(", q, ")\t", Fr(bound), "\t", Float(bound), "\t", Runtime()-t0, "ms\n");
od;
AppendTo(OUTFILE, "DONE\n");
