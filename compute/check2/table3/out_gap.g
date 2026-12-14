#############################################################################
##
##  out_gap.g -- Out(S) for task TASK_INDEX of tasks.g by GAP's own
##  AutomorphismGroup (no use of the formulas), as a check of out_formula.g.
##  S is built from GAP's matrix groups SL, SU, Sp, Omega acting on lines.
##  Expects T3SRC, OUTDIR, TASK_INDEX.
##
#############################################################################
Read(Concatenation(T3SRC, "/tasks.g"));

ProjImage := function(Q)
  local F, d, v, orb;
  F := FieldOfMatrixGroup(Q); d := DimensionOfMatrixGroup(Q);
  v := List([1..d], j -> Zero(F)); v[1] := One(F);
  orb := Orbit(Q, v, OnLines);
  return Image(ActionHomomorphism(Q, orb, OnLines));
end;

MaxIndCount := function(P)
  return Maximum(List(ConjugacyClassesSubgroups(P), c ->
    Length(Set(List(ConjugacyClassesSubgroups(Representative(c)),
      e -> Size(Representative(c)) / Size(Representative(e)))))));
end;

t := TASKS[TASK_INDEX];
s := t[2]; par := t[3]; n := t[4];
if s = "L" then Q := SL(par[1], par[2]);
elif s = "2A" then Q := SU(par[1] + 1, par[2]);
elif s = "C" then Q := Sp(2 * par[1], par[2]);
elif s = "D" then Q := Omega(+1, 2 * par[1], par[2]);
elif s = "2D" then Q := Omega(-1, 2 * par[1], par[2]);
fi;
S := ProjImage(Q);
if Size(S) <> n or not IsSimpleGroup(S) then Error("wrong group"); fi;
S := Image(SmallerDegreePermutationRepresentation(S));
t0 := Runtime();
A := AutomorphismGroup(S);
nice := NiceMonomorphism(A);
P := NiceObject(A);
I := Image(nice, InnerAutomorphismsAutomorphismGroup(A));
hom := NaturalHomomorphismByNormalSubgroup(P, I);
O := Image(hom);
m := MaxIndCount(O);
out := Concatenation(OUTDIR, "/outgap_", String(TASK_INDEX), ".txt");
PrintTo(out, "");
st := OutputTextFile(out, true);
SetPrintFormattingStatus(st, false);
PrintTo(st, "OUTGAP|", TASK_INDEX, "|", t[1], "|", NrMovedPoints(S), "|",
  Size(A) / Size(S), "|", StructureDescription(O), "|", IdGroup(O), "|", m,
  "|", 1/m, "|", Runtime() - t0, "\n");
CloseStream(st);
QUIT;
