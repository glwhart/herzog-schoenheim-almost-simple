# Identify the almost simple groups over A5 and A6 (small), print IdGroup, StructureDescription, Ind(G), sharp sum.
Read("ind.g"); Read("patch.g");
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
for n in [5,6] do
  S := AlternatingGroup(n); IS := IndByMaxes(S); J := JofInd(IS);
  A := AutomorphismGroup(S); hom := NiceMonomorphism(A); P := Image(hom);
  Inn := Image(hom, InnerAutomorphismsAutomorphismGroup(A));
  nat := NaturalHomomorphismByNormalSubgroup(P, Inn); Q := Image(nat);
  for cl in ConjugacyClassesSubgroups(Q) do
    R := Representative(cl); G := PreImage(nat, R); IR := IndByMaxes(R); IG := IndByMaxes(G);
    sharp := 0; for ell in IS do if ell > 1 then sharp := sharp + Number(IR, h -> h*ell in IG)/ell; fi; od;
    AppendTo("ident.out", "A", n, "\t|G|=", Size(G), "\tIdGroup=", IdGroup(G), "\t", StructureDescription(G), "\tdeg-nat-perm\tcrude=", Fr(Length(IR)*(J-1)), "\tsharp=", Fr(sharp), "\tInd(G)=", IG, "\n");
  od;
od;
