#############################################################################
##
##  bound.g -- rigorous upper bounds on J(S) - 1 for the simple groups of
##  Table 3 of paper 1, written for the Table 3 check.  Read lib.g first.
##
##  For a finite group X let O(X) = { |H| : H <= X } (subgroup orders), so
##  Ind(X) = { |X|/d : d in O(X) } and
##      J(S) - 1 = sum of d/|S| over d in O(S), d < |S|.
##  Every proper subgroup lies in a maximal one, so O(S) \ {|S|} is the union
##  of O(M) over the maximal subgroups M.  We compute, for each class of
##  maximal subgroups M, a set Sup(M) that CONTAINS O(M), and then
##      J(S) - 1  <=  sum of d/|S| over d in the union of the Sup(M)
##  (the "union bound").  We also report the weaker "sum bound", the sum of
##  (sum of Sup(M))/|S| over the distinct sets Sup(M); it is the analogue of
##  sum_M J(M)/[S:M] in the paper.
##
##  The superset Sup(M).  If N is a normal subgroup of X and H <= X, then
##  |H| = |H meet N| * |HN/N|, with H meet N <= N and HN/N <= X/N.  Along a
##  composition series of M this gives
##      O(M)  is contained in  { product of d_i : d_i in O(F_i) }
##  over the composition factors F_i.  For a factor of prime order p,
##  O(F_i) = {1, p}.  For a nonabelian simple factor T:
##    * |T| <= 10^7 (and M23, M24, J3, HS, McL): O(T) exactly, from the
##      earlier second computation (../simple/check2_task1.csv, recursion
##      over maximal subgroups without TomLib); the factor is identified by
##      its order, and where two simple groups have the same order the union
##      of their sets is used;
##    * larger T, depth 0: all divisors of |T|;
##    * larger T, depth k >= 1: {|T|} together with the union of Sup(K) at
##      depth k-1 over the maximal subgroups K of T (ClassicalMaximals 1.2);
##      if two simple groups have order |T| (B_m(q) and C_m(q), q odd), the
##      union over both.
##  A solvable M gets all divisors of |M|; a simple M is treated as a factor.
##
#############################################################################

Read(Concatenation(T3SRC, "/small_simple.g"));

SMALLMAX := 10^7;
SMALL_BY_ORDER := rec();
for e in SMALL_SIMPLE do
  ky := String(e[2]);
  Oe := Set(List(e[3], i -> e[2] / i));
  if IsBound(SMALL_BY_ORDER.(ky)) then
    SMALL_BY_ORDER.(ky) := Union(SMALL_BY_ORDER.(ky), Oe);
  else
    SMALL_BY_ORDER.(ky) := Oe;
  fi;
od;

# A * Div(m) = { a*b : a in A, b | m }, one prime at a time.
TimesDivisors := function(A, m)
  local c, i;
  A := Set(A);
  if m = 1 then return A; fi;
  for c in Collected(Factors(m)) do
    for i in [1..c[2]] do A := Union(A, c[1] * A); od;
  od;
  return A;
end;

IdKey := function(id)
  return Concatenation(id.series, "_",
    ReplacedString(ReplacedString(String(id.parameter), " ", ""), "\n", ""));
end;

# Identification records of all simple groups of order n > 10^7.  The only
# coincidences of orders in that range are B_m(q), C_m(q) (m >= 3, q odd).
SimpleIdsOfOrder := function(n)
  local info, m, q, ids;
  info := IsomorphismTypeInfoFiniteSimpleGroup(n);
  if info = fail then Error("no simple group of order ", n); fi;
  info := ShallowCopy(info);
  # GAP returns no series when the order does not decide between B_m(q)
  # and C_m(q); the parameter [m, q] is then given.
  if not IsBound(info.series) and IsBound(info.parameter)
     and PositionSublist(info.name, "B(") <> fail
     and PositionSublist(info.name, "C(") <> fail then
    info.series := "B";
  fi;
  if not IsBound(info.series) or not IsBound(info.parameter) then
    Error("cannot identify the simple group of order ", n, ": ", info);
  fi;
  if info.series in [ "B", "C" ] and IsList(info.parameter)
     and info.parameter[1] >= 3 and IsOddInt(info.parameter[2]) then
    m := info.parameter[1]; q := info.parameter[2];
    ids := [ rec(series := "B", parameter := [ m, q ],
                 shortname := Concatenation("O", String(2*m+1), "(", String(q), ")")),
             rec(series := "C", parameter := [ m, q ],
                 shortname := Concatenation("S", String(2*m), "(", String(q), ")")) ];
    return ids;
  fi;
  if not IsBound(info.shortname) then info.shortname := info.name; fi;
  return [ info ];
end;

SUPMEMO := rec();
SUPLOG := [];     # one line per large simple group bounded via its maxes
SupOrdGroup := fail;   # forward declaration

SupOrdSimpleById := function(id, n, depth)
  local key, r, A, M;
  if IsBound(SMALL_BY_ORDER.(String(n))) then
    return SMALL_BY_ORDER.(String(n));
  fi;
  if n <= SMALLMAX then Error("simple group of order ", n, " missing"); fi;
  if depth = 0 then return DivisorsInt(n); fi;
  key := Concatenation(IdKey(id), "_d", String(depth));
  if IsBound(SUPMEMO.(key)) then return SUPMEMO.(key); fi;
  if not id.series in [ "L", "2A", "C", "B", "D", "2D" ] then
    LOG("no ClassicalMaximals for ", id.shortname, ": all divisors used");
    Add(SUPLOG, [ id.shortname, n, depth, "not classical: all divisors" ]);
    SUPMEMO.(key) := DivisorsInt(n);
    return SUPMEMO.(key);
  fi;
  LOG("  inner group ", id.shortname, " (order ", n, ") at depth ", depth);
  r := GetSimpleMaxes(id, n);
  A := [ n ];
  for M in r.maxes do
    A := Union(A, SupOrdGroup(M, depth - 1));
  od;
  Add(SUPLOG, [ id.shortname, n, depth, r.check, Sum(A, d -> d) / n - 1 ]);
  SUPMEMO.(key) := A;
  return A;
end;

SupOrdSimpleByOrder := function(n, depth)
  local A, id;
  if IsBound(SMALL_BY_ORDER.(String(n))) then
    return SMALL_BY_ORDER.(String(n));
  fi;
  A := [];
  for id in SimpleIdsOfOrder(n) do
    A := Union(A, SupOrdSimpleById(id, n, depth));
  od;
  return A;
end;

# Composition factor orders of M, from a composition series.
CompFactorOrders := function(M)
  local cs, f;
  cs := CompositionSeries(M);
  f := List([1..Length(cs) - 1], i -> Size(cs[i]) / Size(cs[i+1]));
  if Product(f) <> Size(M) then Error("composition series of wrong length"); fi;
  return f;
end;

SupOrdGroup := function(M, depth)
  local n, f, solv, A, x;
  n := Size(M);
  if n = 1 then return [ 1 ]; fi;
  if IsPrimePowerInt(n) or IsSolvableGroup(M) then return DivisorsInt(n); fi;
  if IsNonabelianSimpleGroup(M) then
    return SupOrdSimpleByOrder(n, depth);
  fi;
  f := CompFactorOrders(M);
  solv := Product(Filtered(f, IsPrimeInt));
  A := [ 1 ];
  for x in Filtered(f, y -> not IsPrimeInt(y)) do
    A := Set(ListX(A, SupOrdSimpleByOrder(x, depth), \*));
  od;
  return TimesDivisors(A, solv);
end;

# The bound for S, given its maximal subgroups (record from GetSimpleMaxes).
TopBound := function(n, maxes, depth)
  local U, rows, M, t0, O, f, sets, s, sumb;
  U := [];
  rows := [];
  sets := [];
  for M in maxes do
    t0 := Runtime();
    O := SupOrdGroup(M, depth);
    if Maximum(O) <> Size(M) or ForAny(O, d -> Size(M) mod d <> 0) then
      Error("superset is not a set of divisors of |M|");
    fi;
    if IsSolvableGroup(M) then f := "solvable";
    elif IsNonabelianSimpleGroup(M) then f := "simple";
    else f := Filtered(CompFactorOrders(M), y -> not IsPrimeInt(y)); fi;
    Add(rows, [ Size(M), f, Length(O), Sum(O) / n, Runtime() - t0 ]);
    U := Union(U, O);
    if not O in sets then Add(sets, O); fi;
  od;
  sumb := Sum(sets, s -> Sum(s) / n);
  return rec(union := Sum(U) / n, sum := sumb, rows := rows, nU := Length(U));
end;
