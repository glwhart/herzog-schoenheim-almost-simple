#############################################################################
##
##  lib.g -- copied from hs/compute/check2/simple/lib.g (the earlier second
##  computation) for the Table 3 check.  Changes from that file:
##    * ClassicalMaximals 1.2 (not 1.1) is loaded, from our own folder;
##    * the orthogonal series D (O+) and 2D (O-) are passed to the package;
##    * AtlasRep data are read from this check's own folder.
##
##  Second, independent computation of the subgroup index sets
##  Ind(X) = { [X:H] : H <= X } for the simple groups of paper 1.
##
##  We work with the set of subgroup ORDERS O(X) = { |H| : H <= X }; then
##  Ind(X) = { |X|/d : d in O(X) }.
##
##  Method (Task 1): recursion over conjugacy classes of maximal subgroups,
##      O(X) = { |X| } \cup  U_{M maximal in X}  O(M),
##  with these sources of maximal subgroups:
##    * alternating groups: GAP's MaximalSubgroupsSymmAlt (intransitive,
##      imprimitive, and primitive maximal subgroups from the primitive
##      groups library);
##    * classical groups L, U, S: the ClassicalMaximals package (explicit
##      constructions of the Aschbacher classes, complete for dimension <= 12),
##      mapped to the simple group by the action on an orbit of 1-spaces;
##    * small sporadic and exceptional groups (order <= 10^6): GAP's own
##      subgroup lattice (cyclic extension method, with the table of marks
##      library NOT loaded);
##    * large sporadic and exceptional groups (M23, M24, J3, HS, McL, G2(3)):
##      the straight-line programs for all maximal subgroups in AtlasRep;
##    * every non-simple group: GAP's MaximalSubgroupClassReps.
##  Each list of maximal subgroups of a simple group is checked against the
##  orders of the maximal subgroups recorded in the character table library
##  (CTblLib), where it has them; a disagreement stops the run unless a
##  replacement is coded below (only U3(8) needed one: see MaxesU38).
##  The table of marks library (TomLib) is never loaded, and GAP's own
##  automatic lookups of maximal subgroups in TomLib or AtlasRep are switched
##  off, so the only data used are the ones named above.
##
##  Shortcuts (all theorems): a supersolvable group has subgroups of every
##  order dividing |X|; every prime power dividing |X| is a subgroup order
##  (Sylow); a solvable group has Hall subgroups for every set of primes.
##  A maximal subgroup M is skipped when every divisor of |M| is already
##  known to be a subgroup order of X.  Results are memoized by IdGroup
##  (orders <= 2000 where the small groups library identifies them) and by
##  the isomorphism type of nonabelian simple groups.
##
#############################################################################

T3DIR := "/nobackup/autodelete/usr/$USER/hs_check2_table3";
ATLASDIR := Concatenation(T3DIR, "/atlasdata/");
SetUserPreference("AtlasRep", "AtlasRepDataDirectory", ATLASDIR);
SetUserPreference("AtlasRep", "AtlasRepAccessRemoteFiles", false);
# ClassicalMaximals 1.2 (27 Nov 2026), unpacked from the release tarball.
SetPackagePath("ClassicalMaximals",
  Concatenation(T3DIR, "/pkg/ClassicalMaximals-1.2"));
LoadPackage("ClassicalMaximals" : OnlyNeeded);
if GAPInfo.PackagesLoaded.classicalmaximals[2] <> "1.2" then
  Error("expected ClassicalMaximals 1.2, got ",
        GAPInfo.PackagesLoaded.classicalmaximals[2]);
fi;
LoadPackage("ctbllib" : OnlyNeeded);   # only to check orders of maxes
if IsPackageLoaded("tomlib") then
  Error("the table of marks library is loaded; this check must not use it");
fi;
# GAP's MaxesAlmostSimple first asks TomDataMaxesAlmostSimple, which looks
# in TomLib and then (for simple groups) in AtlasRep.  Switch that off.
MakeReadWriteGlobal("TomDataMaxesAlmostSimple");
TomDataMaxesAlmostSimple := function(G) return fail; end;
MakeReadOnlyGlobal("TomDataMaxesAlmostSimple");

START_TIME := Runtime();
LOG := function(arg)
  CallFuncList(Print, Concatenation(["#LOG [", String(Runtime() - START_TIME),
    " ms] "], arg, ["\n"]));
end;

# Append one line to a file, without GAP's line breaking of long output.
EmitLine := function(arg)
  local s;
  s := OutputTextFile(arg[1], true);
  SetPrintFormattingStatus(s, false);
  CallFuncList(PrintTo, Concatenation([ s ], arg{[2..Length(arg)]}, [ "\n" ]));
  CloseStream(s);
end;

SUBORD_MEMO := rec();
SIMPLE_MEMO := rec();
SIMPLE_SOURCE := rec();
NCALLS := 0;

# Names of the large sporadic/exceptional groups in AtlasRep, by order.
ATLAS_BY_ORDER := [ [ 10200960, "M23" ], [ 244823040, "M24" ],
  [ 50232960, "J3" ], [ 44352000, "HS" ], [ 898128000, "McL" ],
  [ 4245696, "G2(3)" ] ];

SimpleKey := function(X)
  local id;
  id := DataAboutSimpleGroup(X).idSimple;
  if not IsBound(id.parameter) then   # sporadic groups
    return Concatenation(id.series, "_", id.shortname);
  fi;
  return Concatenation(id.series, "_", ReplacedString(String(id.parameter),
    " ", ""));
end;

# Orbit of 1-spaces of smallest length among the orbits of the standard basis
# vectors; the action on it is the action of Q modulo scalars.
ProjectiveActionHom := function(Q)
  local F, d, best, i, v, orb;
  F := FieldOfMatrixGroup(Q);
  d := DimensionOfMatrixGroup(Q);
  best := fail;
  for i in [1..d] do
    v := List([1..d], j -> Zero(F));
    v[i] := One(F);
    orb := Orbit(Q, v, OnLines);
    if best = fail or Length(orb) < Length(best) then best := orb; fi;
  od;
  return ActionHomomorphism(Q, best, OnLines);
end;

# Maximal subgroups from the straight-line programs in AtlasRep (data files
# downloaded beforehand into ATLASDIR).  Returns fail if AtlasRep does not
# have all maximal subgroups of the group locally.
AtlasMaxes := function(name, order)
  local G, inf, m, hom, i;
  inf := AtlasRepInfoRecord(name);
  if inf = fail or not IsBound(inf.nrMaxes) or not IsBound(inf.slpMaxes)
     or inf.slpMaxes[1] <> [1..inf.nrMaxes] then
    return fail;
  fi;
  if name = "G2(3)" then
    G := AtlasGroup(name, Dimension, 7, Ring, GF(3));
  else
    G := AtlasGroup(name, IsPermGroup, true);
  fi;
  if G = fail then return fail; fi;
  m := List([1..inf.nrMaxes], i -> AtlasSubgroup(G, i));
  if ForAny(m, x -> x = fail) then return fail; fi;
  if IsMatrixGroup(G) then
    hom := ProjectiveActionHom(G);
    G := Image(hom);
    m := List(m, M -> Image(hom, M));
  fi;
  if Size(G) <> order then Error("wrong order for ", name); fi;
  for i in [1..inf.nrMaxes] do
    if Size(m[i]) <> inf.sizesMaxes[i] then
      Error("maximal subgroup ", i, " of ", name, " has the wrong order");
    fi;
  od;
  return rec(group := G, maxes := m,
             source := Concatenation("AtlasRep maxes of ", name));
end;

# Returns rec(group, maxes, source): a group H isomorphic to the simple
# group with identification record id, and representatives of (at least) all
# isomorphism types of maximal subgroups of H.  Returns rec(lattice := true)
# for the small sporadic/exceptional groups, which are done by their lattice,
# and rec(failed := reason) if the classical construction is inconsistent.
SimpleMaxesByType := function(id, order)
  local H, m, type, dim, q, mats, Q, hom, name, r, pos;
  if id.series = "A" then
    H := AlternatingGroup(id.parameter);
    m := MaximalSubgroupsSymmAlt(H, false);
    if m = fail then Error("no maximal subgroups for A", id.parameter); fi;
    return rec(group := H, maxes := m, source := "MaximalSubgroupsSymmAlt");
  elif id.series in [ "L", "2A", "C", "B", "D", "2D" ] then
    q := id.parameter[2];
    if id.series = "L" then
      type := "L"; dim := id.parameter[1];
    elif id.series = "2A" then
      type := "U"; dim := id.parameter[1] + 1;
    elif id.series = "D" then
      type := "O+"; dim := 2 * id.parameter[1];
    elif id.series = "2D" then
      type := "O-"; dim := 2 * id.parameter[1];
    elif id.series = "C" or (id.series = "B" and IsEvenInt(q)) then
      # B(d,q) = O(2d+1,q) is isomorphic to C(d,q) = S(2d,q) for q even
      type := "S"; dim := 2 * id.parameter[1];
    else
      type := "O"; dim := 2 * id.parameter[1] + 1;
    fi;
    if type = "L" and dim = 2 then
      # GAP's wrapper calls the package and adds the two classes of SL(2,5)
      # if the package omits them.
      mats := ClassicalMaximals("L", 2, q);
    else
      mats := ClassicalMaximalsGeneric(type, dim, q);
    fi;
    if mats = fail then Error("ClassicalMaximals failed for ", id); fi;
    Q := Group(Concatenation(List(mats, GeneratorsOfGroup)));
    hom := ProjectiveActionHom(Q);
    H := Image(hom);
    if Size(H) <> order or not IsSimpleGroup(H) then
      return rec(failed := Concatenation("the maximal subgroups from ",
        "ClassicalMaximals(", type, ",", String(dim), ",", String(q),
        ") generate a group of order ", String(Size(H)), " mod scalars"));
    fi;
    m := List(mats, M -> Image(hom, M));
    if ForAny(m, M -> Size(M) = order) then
      Error("a listed maximal subgroup is the whole group for ", id);
    fi;
    return rec(group := H, maxes := m,
               source := Concatenation("ClassicalMaximals(", type, ",",
                 String(dim), ",", String(q), ")"));
  else
    pos := PositionProperty(ATLAS_BY_ORDER, x -> x[1] = order);
    if pos = fail then
      if order > 10^6 then
        Error("no source of maximal subgroups for ", id);
      fi;
      return rec(lattice := true);
    fi;
    name := ATLAS_BY_ORDER[pos][2];
    r := AtlasMaxes(name, order);
    if r = fail then Error("AtlasRep data missing for ", name); fi;
    return r;
  fi;
end;

# ClassicalMaximals 1.1 returns, for SU(3,8), three subgroups of order 168
# defined over GF(2) in place of the subfield subgroups (normalizers of
# SU(3,2)), and its Borel subgroup is not inside the same SU(3,8) as the
# other maxes (so together they generate SL(3,64)).  Here we use GAP's
# SU(3,8), acting on its 513 isotropic points, and take
#   * the stabilizer of a point (the Borel subgroup, class C1),
#   * the package's maxes that do lie in GAP's SU(3,8) (3 x L2(8),
#     (9x3).S3, 19:3 after factoring out the centre),
#   * the normalizer of the image of SU(3,2) (over GF(4), a subfield of
#     GF(64)), the subfield class C5.
MaxesU38 := function()
  local mats, good, Q, hom, H, m, sub;
  mats := ClassicalMaximalsGeneric("U", 3, 8);
  Q := SU(3, 8);
  good := Filtered(mats, M -> IsSubset(Q, M) and Size(M) <> 32256);
  if not IsSubset(Q, SU(3, 2)) then Error("SU(3,2) is not inside SU(3,8)"); fi;
  hom := ProjectiveActionHom(Q);
  H := Image(hom);
  if NrMovedPoints(H) <> 513 then Error("expected the 513 isotropic points"); fi;
  m := [ Stabilizer(H, 1) ];
  Append(m, List(good, M -> Image(hom, M)));
  sub := Image(hom, SU(3, 2));
  Add(m, Normalizer(H, sub));
  return rec(group := H, maxes := m,
    source := Concatenation("U3(8) built by hand: point stabilizer on the 513 ",
      "isotropic points, the ", String(Length(good)), " ClassicalMaximals(U,3,8) ",
      "classes inside GAP's SU(3,8), and the normalizer of SU(3,2)"));
end;

# Compare the set of orders of the maximal subgroups found with the orders of
# the maximal subgroups recorded in the character table library (where the
# library has the table and knows all its maxes).  Used only as a check.
CTBL_CHECKS := [];
CheckMaxesWithCTblLib := function(id, maxes)
  local t, a, b;
  t := CharacterTable(id.shortname);
  if t = fail or not HasMaxes(t) then return "no CTblLib maxes"; fi;
  a := Set(List(Maxes(t), x -> Size(CharacterTable(x))));
  b := Set(List(maxes, Size));
  if a = b then return true; fi;
  return [ a, b ];
end;

SubOrd := fail;   # forward declaration

# Union of O(M) over the maximal subgroups M (sorted largest first), starting
# from the set 'have' of orders already known.
UnionOverMaxes := function(n, have, maxes)
  local divs, M;
  divs := DivisorsInt(n);
  if Length(have) = Length(divs) then return have; fi;
  maxes := ShallowCopy(maxes);
  SortBy(maxes, M -> -Size(M));
  for M in maxes do
    if not IsSubset(have, DivisorsInt(Size(M))) then
      have := Union(have, SubOrd(M));
      if Length(have) = Length(divs) then break; fi;
    fi;
  od;
  return have;
end;

# Maximal subgroups of the simple group with identification record id and
# order n, checked against CTblLib (see the header).  Returns the record of
# SimpleMaxesByType, with the component check added.
GetSimpleMaxes := function(id, n)
  local r, chk, note, src;
  r := SimpleMaxesByType(id, n);
  if IsBound(r.lattice) then return r; fi;
  note := "";
  if IsBound(r.failed) then
    chk := r.failed;
  else
    chk := CheckMaxesWithCTblLib(id, r.maxes);
  fi;
  if IsList(chk) and not IsString(chk) or IsBound(r.failed) then
    # the first source is wrong: say so, and use the replacement
    if IsBound(r.source) then src := r.source; else src := "ClassicalMaximals"; fi;
    LOG("MISMATCH for ", id.shortname, ": ", chk);
    Add(CTBL_CHECKS, [ id.shortname, src, chk ]);
    note := Concatenation(" (replaces ", src, ", which is inconsistent: ",
              ReplacedString(String(chk), "\n", ""), ")");
    if id.shortname = "U3(8)" then
      r := MaxesU38();
    else
      r := AtlasMaxes(id.shortname, n);
    fi;
    if r = fail then Error("no usable maximal subgroups for ", id); fi;
    chk := CheckMaxesWithCTblLib(id, r.maxes);
    if IsList(chk) and not IsString(chk) then
      Error("replacement maxes disagree with CTblLib for ", id);
    fi;
  fi;
  LOG("  ", id.shortname, ": ", Length(r.maxes), " maximal subgroups from ",
      r.source, ", orders ", List(r.maxes, Size), "; CTblLib check: ", chk);
  if chk = true then
    chk := "orders of maxes agree with CTblLib";
  fi;
  r.check := Concatenation(r.source, note, "; ", chk);
  return r;
end;

SimpleOrders := function(X)
  local id, key, n, r, have;
  key := SimpleKey(X);
  if IsBound(SIMPLE_MEMO.(key)) then return SIMPLE_MEMO.(key); fi;
  id := DataAboutSimpleGroup(X).idSimple;
  n := Size(X);
  LOG("start simple ", id.shortname, " order ", n);
  r := GetSimpleMaxes(id, n);
  if IsBound(r.lattice) then
    X := Image(SmallerDegreePermutationRepresentation(X));
    have := Set(List(ConjugacyClassesSubgroups(X), c -> Size(Representative(c))));
    SIMPLE_SOURCE.(key) := "subgroup lattice (cyclic extension, no TomLib)";
  else
    have := Filtered(DivisorsInt(n), d -> d = 1 or d = n or IsPrimePowerInt(d));
    have := UnionOverMaxes(n, have, r.maxes);
    SIMPLE_SOURCE.(key) := r.check;
  fi;
  SIMPLE_MEMO.(key) := have;
  LOG("done simple ", id.shortname, " : ", Length(have), " subgroup orders");
  return have;
end;

SubOrd := function(X)
  local n, key, have, pi;
  NCALLS := NCALLS + 1;
  n := Size(X);
  if n = 1 then return [1]; fi;
  if IsPrimePowerInt(n) then return DivisorsInt(n); fi;
  if IsSolvableGroup(X) and IsSupersolvableGroup(X) then
    return DivisorsInt(n);
  fi;
  if IsNonabelianSimpleGroup(X) then return SimpleOrders(X); fi;
  key := fail;
  if n <= 2000 and IdGroupsAvailable(n) then
    key := Concatenation("id", ReplacedString(String(IdGroup(X)), " ", ""));
    if IsBound(SUBORD_MEMO.(key)) then return SUBORD_MEMO.(key); fi;
  fi;
  have := Filtered(DivisorsInt(n), d -> d = 1 or d = n or IsPrimePowerInt(d));
  if IsSolvableGroup(X) then
    # Hall pi-subgroups exist for every set pi of primes
    pi := Collected(Factors(n));
    have := Union(have, List(Combinations(pi), c -> Product(c, x -> x[1]^x[2])));
  fi;
  have := UnionOverMaxes(n, have, MaximalSubgroupClassReps(X));
  if key <> fail then SUBORD_MEMO.(key) := have; fi;
  return have;
end;

# J(X) - 1 = sum of 1/m over the indices m > 1
JMinusOne := function(n, orders)
  return Sum(Filtered(List(orders, d -> n / d), m -> m > 1), m -> 1/m);
end;
