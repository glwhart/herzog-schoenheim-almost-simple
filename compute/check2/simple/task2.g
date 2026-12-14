#############################################################################
##
##  task2.g -- the sharp test value T(G) for every almost simple group G with
##  socle S, for one simple group S of order <= 10^7.  Expects TASK_INDEX
##  (1..97, GAP's order of AllSmallNonabelianSimpleGroups([1..10^7])),
##  WORKDIR and OUTDIR.
##
##  Method.  Aut(S) is built by GAP's AutomorphismGroup and made a permutation
##  group P; its socle is S.  For each conjugacy class of subgroups B of
##  Out(S) = P/S, G is the preimage of B.  The subgroup classes of S are
##  computed by GAP's own lattice algorithm (cyclic extension; the table of
##  marks library is not loaded).  The subgroup orders of G come from them by
##  OrdersViaNormal below: every H <= G meets S in some K, and H/K is then a
##  complement to N_S(K)/K inside a subgroup of N_G(K)/K.  From these,
##      T(G) = sum over l in Ind(S), l > 1, of
##             #{ h in Ind(G/S) : h*l in Ind(G) } / l .
##  The orders of the subgroups of S found here are written out too, as a
##  second check of Task 1 (which uses maximal subgroups instead).  In a second
##  pass, GAP's ExtendSubgroupsOfNormal(G, S, ...) computes all subgroup
##  classes of G as a check on OrdersViaNormal (it is slow for some G; the
##  results of the first pass are written before it starts).
##  With SUBS_FROM_MAXES := true the subgroups of S are instead taken from the
##  subgroup classes of the maximal subgroups of S (from lib.g); this is for
##  the groups whose full lattice is too slow.
##
#############################################################################
Read(Concatenation(WORKDIR, "/lib.g"));

# |Out(S)| from the standard formulas, used only as a check.
OutOrderFormula := function(id)
  local d, q, f, p;
  if id.series = "A" then
    if id.parameter = 6 then return 4; else return 2; fi;
  elif id.series = "Spor" then
    if id.shortname in [ "M12", "M22", "J2", "HS", "McL", "J3" ] then return 2; fi;
    return 1;
  fi;
  if IsInt(id.parameter) then
    q := id.parameter;          # Sz(q), G2(q)
  else
    q := id.parameter[2];
  fi;
  p := SmallestRootInt(q); f := LogInt(q, p);
  if id.series = "L" then
    d := id.parameter[1];
    if d = 2 then return Gcd(2, q-1) * f; fi;
    return Gcd(d, q-1) * f * 2;
  elif id.series = "2A" then
    d := id.parameter[1] + 1;
    return Gcd(d, q+1) * 2 * f;
  elif id.series = "C" or id.series = "B" then
    d := id.parameter[1];
    if d = 2 and p = 2 then return f * 2; fi;
    return Gcd(2, q-1) * f;
  elif id.series = "2B" then
    return f;
  elif id.series = "G" then
    if p = 3 then return 2 * f; fi;
    return f;
  fi;
  return fail;
end;

# Orders of all subgroups of G, given representatives repsS of the
# S-conjugacy classes of subgroups of the normal subgroup S of G.
# For H <= G let K = H meet S.  Then H <= N_G(K), H meets N_S(K) in K, and
# H/K is a complement to N_S(K)/K in P/K, where P = H N_S(K) is the preimage
# of the subgroup a = H N_S(K)/N_S(K) of N_G(K)/N_S(K) (which embeds in G/S).
# Conversely each such complement gives a subgroup of order |K| |a|.
# Conjugating H moves K to its class representative without changing |H|.
OrdersViaNormal := function(G, S, repsS)
  local orders, K, M, no, q, ca, a, prea, hom, c;
  orders := [];
  for K in repsS do
    AddSet(orders, Size(K));
    M := Normalizer(G, K);
    no := Intersection(M, S);
    if Size(M) > Size(no) then
      q := NaturalHomomorphismByNormalSubgroup(M, no);
      for ca in ConjugacyClassesSubgroups(Image(q)) do
        a := Representative(ca);
        if Size(a) > 1 and not (Size(K) * Size(a)) in orders then
          prea := PreImage(q, a);
          hom := NaturalHomomorphismByNormalSubgroup(prea, K);
          c := ComplementClassesRepresentatives(Image(hom), Image(hom, no));
          if Length(c) > 0 then AddSet(orders, Size(K) * Size(a)); fi;
        fi;
      od;
    fi;
  od;
  return orders;
end;

LIST := AllSmallNonabelianSimpleGroups([1..10^7]);
if Length(LIST) <> 97 then Error("expected 97 simple groups"); fi;
S := LIST[TASK_INDEX];
id := DataAboutSimpleGroup(S).idSimple;
n := Size(S);
FROM_MAXES := IsBound(SUBS_FROM_MAXES) and SUBS_FROM_MAXES = true;
if FROM_MAXES then
  # use our own copy of S, whose maximal subgroups we know (lib.g)
  RMAX := GetSimpleMaxes(id, n);
  if IsBound(RMAX.lattice) then Error("no maxes for this group"); fi;
  S := RMAX.group;
fi;
out := Concatenation(OUTDIR, "/task2_", String(TASK_INDEX), ".txt");
LOG("task2 index ", TASK_INDEX, " group ", id.shortname, " order ", n);

A := AutomorphismGroup(S);
isoA := IsomorphismPermGroup(A);
red := SmallerDegreePermutationRepresentation(Image(isoA));
P := Image(red);
Ssoc := Socle(P);
if Size(Ssoc) <> n or not IsSimpleGroup(Ssoc) then Error("socle is not S"); fi;
nout := Size(P) / n;
if nout <> OutOrderFormula(id) then
  Error("|Out(S)| = ", nout, " but the formula gives ", OutOrderFormula(id));
fi;
LOG("Aut(S) on ", NrMovedPoints(P), " points, |Out(S)| = ", nout);
hom := NaturalHomomorphismByNormalSubgroup(P, Ssoc);
Q := Image(hom);
cQ := ShallowCopy(ConjugacyClassesSubgroups(Q));
SortBy(cQ, c -> Size(Representative(c)));
LOG(Length(cQ), " classes of subgroups of Out(S)");

t0 := Runtime();
if not FROM_MAXES then
  latS := ConjugacyClassesSubgroups(Ssoc);
  repsS := List(latS, Representative);
else
  # Representatives of all S-classes of subgroups of S, possibly with
  # repetitions: every proper subgroup lies in a maximal subgroup.  The maxes
  # are mapped into P by inner automorphisms and then conjugated by
  # representatives of Out(S), so that every S-class of maxes is met.
  phi := GroupHomomorphismByImagesNC(S, P, GeneratorsOfGroup(S),
           List(GeneratorsOfGroup(S), g -> ImageElm(red,
             ImageElm(isoA, ConjugatorAutomorphismNC(S, g)))));
  if Image(phi) <> Ssoc then Error("inner automorphisms do not give the socle"); fi;
  mx := [];
  for M in RMAX.maxes do
    for tr in RightTransversal(P, Ssoc) do
      Mt := Image(phi, M)^tr;
      # drop only exact repeats: a conjugacy test between non-conjugate
      # subgroups can be very slow (U3(8)), and repeats do no harm
      if ForAll(mx, X -> X <> Mt) then
        Add(mx, Mt);
      fi;
    od;
  od;
  LOG(Length(mx), " maximal subgroups of S (all S-classes, maybe repeated): ", List(mx, Size));
  repsS := [ Ssoc ];
  for M in mx do
    Append(repsS, List(ConjugacyClassesSubgroups(M), Representative));
  od;
  latS := repsS;
fi;
OS := Set(List(repsS, Size));
LOG("subgroups of S: ", Length(latS), " representatives, ", Runtime() - t0, " ms");
if IsBound(CHECK_ONLY) and CHECK_ONLY = true then
  out := Concatenation(OUTDIR, "/task2_", String(TASK_INDEX), "_pass1_rerun.txt");
fi;
PrintTo(out, "");
EmitLine(out, "LATTICE|", TASK_INDEX, "|", id.shortname, "|", n, "|",
  Length(latS), "|", JMinusOne(n, OS), "|",
  JoinStringsWithSeparator(List(Reversed(List(OS, d -> n / d)), String), ","),
  "|", Runtime() - t0);
IndS := Set(List(OS, d -> n / d));

k := 0;
for c in cQ do
  k := k + 1;
  t0 := Runtime();
  B := Representative(c);
  G := PreImage(hom, B);
  if Size(B) = 1 then
    OG := OS;
  else
    OG := OrdersViaNormal(G, Ssoc, repsS);
  fi;
  OB := Set(List(ConjugacyClassesSubgroups(B), x -> Size(Representative(x))));
  IndB := Set(List(OB, d -> Size(B) / d));
  IndG := Set(List(OG, d -> Size(G) / d));
  T := Sum(Filtered(IndS, l -> l > 1), l -> Number(IndB, h -> h * l in IndG) / l);
  # invariants to tell the groups apart: element orders outside S
  outside := Set(List(Filtered(ConjugacyClasses(G),
                 x -> not Representative(x) in Ssoc), x -> Order(Representative(x))));
  EmitLine(out, "TASK2|", TASK_INDEX, "|", id.shortname, "|", n, "|", k, "|",
    Size(G), "|", StructureDescription(B), "|",
    JoinStringsWithSeparator(List(IndB, String), ","), "|",
    JoinStringsWithSeparator(List(outside, String), ","), "|",
    Length(OG), "|", T, "|", Runtime() - t0);
  EmitLine(out, "INDG|", TASK_INDEX, "|", k, "|",
    JoinStringsWithSeparator(List(IndG, String), ","));
  LOG("G number ", k, " order ", Size(G), " Out-part ", StructureDescription(B),
      " T = ", T, " (", Runtime() - t0, " ms)");
od;
EmitLine(out, "DONE|", TASK_INDEX, "|", Length(cQ));

# Second pass (run as a separate job, CHECK_ONLY := true): GAP's
# ExtendSubgroupsOfNormal as a check of OrdersViaNormal, smallest G first.
# It can be very slow for some G; such checks are simply missing from the
# check file when the job's time limit ends it.
if IsBound(CHECK_ONLY) and CHECK_ONLY = true then
  chk := Concatenation(OUTDIR, "/task2check_", String(TASK_INDEX), ".txt");
  PrintTo(chk, "");
  k := 0;
  for c in cQ do
    k := k + 1;
    B := Representative(c);
    if Size(B) > 1 then
      t0 := Runtime();
      G := PreImage(hom, B);
      OG := OrdersViaNormal(G, Ssoc, repsS);
      OG2 := Set(List(ExtendSubgroupsOfNormal(G, Ssoc, repsS), Size));
      EmitLine(chk, "EXTCHECK|", TASK_INDEX, "|", k, "|", Size(G), "|", OG = OG2,
        "|", Runtime() - t0);
      LOG("check of G number ", k, ": ", OG = OG2);
    fi;
  od;
  EmitLine(chk, "EXTDONE|", TASK_INDEX);
fi;
QUIT;
