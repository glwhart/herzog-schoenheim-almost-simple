#############################################################################
##
##  out_formula.g -- Out(S) for the groups of tasks.g from the standard
##  description of the automorphism groups of the groups of Lie type
##  (diagonal, field and graph automorphisms; Kleidman-Liebeck, Prop. 2.2.3
##  and Table 2.1.D), and the "need" value
##      1 / max |Ind(X)|  over all subgroups X of Out(S).
##  Expects T3SRC, OUTDIR.
##
#############################################################################
Read(Concatenation(T3SRC, "/tasks.g"));

# Out(L_n(q)), n >= 3, q = p^f: <d> : (<f> x <g>), d^(gcd(n,q-1)) = f^f = g^2 = 1,
# d^f = d^p, d^g = d^-1, [f,g] = 1.
OutL := function(n, q)
  local p, f, dd, F, a, b, c;
  p := SmallestRootInt(q); f := LogInt(q, p); dd := Gcd(n, q - 1);
  F := FreeGroup("d", "f", "g"); a := F.1; b := F.2; c := F.3;
  return F / [ a^dd, b^f, c^2, b*a*b^-1*a^-p, c*a*c^-1*a, b*c*b^-1*c^-1 ];
end;
# Out(U_n(q)), n >= 3, q = p^f: <d> : <f>, d^(gcd(n,q+1)) = f^(2f) = 1, d^f = d^p.
OutU := function(n, q)
  local p, f, dd, F, a, b;
  p := SmallestRootInt(q); f := LogInt(q, p); dd := Gcd(n, q + 1);
  F := FreeGroup("d", "f"); a := F.1; b := F.2;
  return F / [ a^dd, b^(2*f), b*a*b^-1*a^-p ];
end;

OutOf := function(t)
  local s, par;
  s := t[2]; par := t[3];
  if s = "L" then return OutL(par[1], par[2]);
  elif s = "2A" then return OutU(par[1] + 1, par[2]);
  elif s = "C" and par[1] >= 3 and par[2] = 2 then
    return TrivialGroup(IsPermGroup);         # S_2m(2), m >= 3: Out = 1
  elif s = "D" and par[1] = 4 and par[2] = 2 then
    return SymmetricGroup(3);                 # O8+(2): triality, Out = S3
  elif s = "D" and par[1] = 4 and par[2] = 3 then
    return SymmetricGroup(4);                 # O8+(3): Out = S4
  elif s = "2D" and par[2] = 2 then
    return CyclicGroup(IsPermGroup, 2);       # O-_2m(2): Out = C2
  fi;
  Error("no formula for ", t);
end;

# max |Ind(X)| over subgroups X of P (one X per conjugacy class suffices)
MaxIndCount := function(P)
  return Maximum(List(ConjugacyClassesSubgroups(P), c ->
    Length(Set(List(ConjugacyClassesSubgroups(Representative(c)),
      e -> Size(Representative(c)) / Size(Representative(e)))))));
end;

out := Concatenation(OUTDIR, "/out_formula.txt");
PrintTo(out, "");
for i in [1..Length(TASKS)] do
  t := TASKS[i];
  G := OutOf(t);
  P := Image(IsomorphismPermGroup(G));
  m := MaxIndCount(P);
  s := OutputTextFile(out, true);
  SetPrintFormattingStatus(s, false);
  PrintTo(s, "OUT|", i, "|", t[1], "|", Size(P), "|", StructureDescription(P),
    "|", IdGroup(P), "|", m, "|", 1/m, "\n");
  CloseStream(s);
od;
QUIT;
