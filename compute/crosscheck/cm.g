# Independent data from ClassicalMaximals for one family (TYPE, DIM) and the field sizes in QLIST.
# For each q: order of the simple group, number of classes of maximal subgroups, their distinct orders,
# the smallest index, and the bound  J(S) - 1 <= sum over distinct maximal orders m of sigma(m)/|S|
# (Garonzi-Margolis Lemma 2.2(2) with no M_i). Nothing here uses the constants of GM Table 3 or the
# index formulas of Kleidman-Liebeck.
LoadPackage("ClassicalMaximals");
Lg := function(arg) AppendTo(OUTFILE, Concatenation(List(arg, String)), "\n"); end;
QuasiSize := function(t, n, q)
  if t = "L" then return Size(SL(n, q)); elif t = "U" then return Size(SU(n, q));
  elif t = "S" then return Size(Sp(n, q)); elif t = "O" then return Size(Omega(0, n, q));
  elif t = "O+" then return Size(Omega(1, n, q)); else return Size(Omega(-1, n, q)); fi;
end;
CentreOrder := function(t, n, q)
  local e;
  if t = "L" then return Gcd(n, q - 1); elif t = "U" then return Gcd(n, q + 1);
  elif t = "S" then return Gcd(2, q - 1); elif t = "O" then return 1; fi;
  if q mod 2 = 0 then return 1; fi;
  if t = "O+" then e := 1; else e := -1; fi;
  return Gcd(4, q^(n/2) - e) / 2;
end;
DoOne := function(t, n, q)
  local t0, QS, z, S, Ms, sizes, idx, ords, JB;
  t0 := Runtime();
  QS := QuasiSize(t, n, q); z := CentreOrder(t, n, q); S := QS / z;
  Ms := ClassicalMaximalsGeneric(t, n, q);
  sizes := List(Ms, Size);
  if ForAny(sizes, s -> not IsInt(QS / s)) then Error("non-integer index"); fi;
  if ForAny(sizes, s -> s mod z <> 0) then Error("maximal subgroup order not divisible by centre order"); fi;
  idx := List(sizes, s -> QS / s);
  ords := Set(List(idx, i -> S / i));
  JB := Sum(ords, m -> Sigma(m)) / S;
  Lg("R\t", t, "\t", n, "\t", q, "\t", S, "\t", Length(Ms), "\t", Length(ords), "\t", Minimum(idx), "\t",
     NumeratorRat(JB), "/", DenominatorRat(JB), "\t", Float(JB), "\t", Runtime() - t0, "\t", ords);
end;
for q in QLIST do
  r := CALL_WITH_CATCH(DoOne, [TYPE, DIM, q]);
  if r[1] <> true then Lg("FAIL\t", TYPE, "\t", DIM, "\t", q, "\t", r[2]); fi;
od;
Lg("DONE\t", TYPE, "\t", DIM);
