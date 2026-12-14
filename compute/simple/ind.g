# Ind(X) by maximal subgroups, memoized on IdGroup when available.
IndMemo := rec();
IndByMaxes := function(X)
  local key, res, cl, M, m, n;
  n := Size(X);
  if n = 1 then return [1]; fi;
  key := fail;
  if IdGroupsAvailable(n) then key := Concatenation(String(n), ",", String(IdGroup(X)[2])); fi;
  if key <> fail and IsBound(IndMemo.(key)) then return IndMemo.(key); fi;
  res := [1];
  for M in ConjugacyClassesMaximalSubgroups(X) do
    M := Representative(M);
    m := n / Size(M);
    UniteSet(res, List(IndByMaxes(M), x -> m*x));
  od;
  if key <> fail then IndMemo.(key) := res; fi;
  return res;
end;
# From a table of marks
IndFromTom := function(tom) local o; o := OrdersTom(tom); return Set(List(o, x -> Maximum(o) / x)); end;
JofInd := function(I) return Sum(I, m -> 1/m); end;
