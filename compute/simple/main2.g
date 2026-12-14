# Usage: set LO, HI, OUTFILE before Read. Processes AllSmallNonabelianSimpleGroups([1..10^7]) entries LO..HI.
Read("ind.g");
Read("patch.g");
LoadPackage("simgrp");
L := AllSmallNonabelianSimpleGroups([1..10^7]);
Dec2 := function(x) if x = fail then return "-"; fi; return String(Float(x)); end;
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
Dec := function(x) return String(Float(x)); end;
ProcessS := function(S, i)
  local t0, I, J, A, hom, P, Inn, nat, Q, cl, R, G, IR, crude, sharp, IG, ell, m, name, status, sn, rows, h, sOrd;
  t0 := Runtime();
  sOrd := Size(S);
  I := IndByMaxes(S); J := JofInd(I);
  A := AutomorphismGroup(S);
  hom := NiceMonomorphism(A);
  P := Image(hom);
  Inn := Image(hom, InnerAutomorphismsAutomorphismGroup(A));
  nat := NaturalHomomorphismByNormalSubgroup(P, Inn);
  Q := Image(nat);
  sn := StructureDescription(S);
  AppendTo(OUTFILE, "S\t", i, "\t", sn, "\t", sOrd, "\t", Fr(J), "\t", Dec(J), "\t", Size(Q), "\t", Length(I), "\t", Runtime()-t0, "\n");
  for cl in ConjugacyClassesSubgroups(Q) do
    R := Representative(cl);
    G := PreImage(nat, R);
    IR := IndByMaxes(R);
    crude := Length(IR) * (J - 1);
    sharp := fail; status := "COVERED";
    if crude >= 1 then
      IG := IndByMaxes(G);
      sharp := 0;
      for ell in I do if ell > 1 then
        m := Number(IR, h -> h*ell in IG);
        sharp := sharp + m/ell;
      fi; od;
      if sharp >= 1 then status := "NOT"; else status := "COVERED(sharp)"; fi;
    fi;
    if not IsSolvable(R) then status := Concatenation(status, ",Q-NONSOLVABLE"); fi;
    AppendTo(OUTFILE, "G\t", i, "\t", sn, "\t", StructureDescription(R), "\t", Size(G), "\t", Length(IR), "\t", Fr(crude), "\t", Dec(crude), "\t",
      Dec2(sharp), "\t", status, "\n");
  od;
end;
Dec2 := function(x) if x = fail then return "-"; fi; return String(Float(x)); end;
for i in [LO..Minimum(HI, Length(L))] do
  r := CALL_WITH_CATCH(ProcessS, [L[i], i]);
  if r[1] <> true then AppendTo(OUTFILE, "FAIL\t", i, "\t", Size(L[i]), "\t", String(r[2]), "\n"); fi;
od;
AppendTo(OUTFILE, "DONE\t", LO, "\t", HI, "\n");
