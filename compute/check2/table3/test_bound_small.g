#############################################################################
##
##  test_bound_small.g -- test of bound.g: for every simple group of order
##  at most 10^7 whose maximal subgroups lib.g can construct (alternating
##  and classical groups), the depth-0 union bound must be at least the
##  exact J(S) - 1 of the earlier second computation (small_simple.g).
##  Expects T3SRC, OUTDIR.
##
#############################################################################
Read(Concatenation(T3SRC, "/lib.g"));
Read(Concatenation(T3SRC, "/bound.g"));

out := Concatenation(OUTDIR, "/test_bound_small.txt");
PrintTo(out, "");
nbad := 0; ntest := 0;
for S in AllSmallNonabelianSimpleGroups([1..10^7]) do
  id := DataAboutSimpleGroup(S).idSimple;
  if not id.series in [ "A", "L", "2A", "B", "C", "D", "2D" ] then continue; fi;
  n := Size(S);
  e := First(SMALL_SIMPLE, x -> x[2] = n and x[1] = id.shortname);
  if e = fail then e := First(SMALL_SIMPLE, x -> x[2] = n); fi;
  exact := Sum(Filtered(e[3], m -> m > 1), m -> 1/m);
  r := GetSimpleMaxes(id, n);
  b := TopBound(n, r.maxes, 0);
  ntest := ntest + 1;
  ok := b.union >= exact and b.sum >= b.union;
  if not ok then nbad := nbad + 1; fi;
  EmitLine(out, "TEST|", id.shortname, "|", e[1], "|", n, "|", Float(exact), "|",
    Float(b.union), "|", Float(b.sum), "|", ok);
od;
EmitLine(out, "SUMMARY|", ntest, " groups tested, ", nbad, " with bound below the exact value");
QUIT;
