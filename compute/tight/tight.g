# usage: set CASE := "L3_13" etc. before Read. Output to OUTFILE.
Fr := function(x) return Concatenation(String(NumeratorRat(x)),"/",String(DenominatorRat(x))); end;
SigmaR := function(n) return Sigma(n)/n; end;
# upper bound for J(M): depth-limited recursion, min with sigma(|M|)/|M|
cache := rec();
UB := function(M, d)
  local n, key, b, maxes, N, s, r;
  n := Size(M);
  if n = 1 then return 1; fi;
  key := Concatenation(String(n), "_", String(d), "_", String(IsSolvable(M)));
  if n <= 2000 and n <> 1024 and IdGroupsAvailable(n) then key := Concatenation(String(n),"_",String(d),"_",String(IdGroup(M)[2])); fi;
  if IsBound(cache.(key)) then return cache.(key); fi;
  b := SigmaR(n);
  if d > 0 then
    r := CALL_WITH_CATCH(MaximalSubgroupClassReps,[M]);
    if r[1] <> true then cache.(key) := b; return b; fi;
    maxes := r[2];
    s := 1;
    for N in maxes do s := s + UB(N, d-1)/(n/Size(N)); od;
    # s counts index-1 plus sum over classes (each class counts only once: bound sum of J(N)/[M:N])
    if s < b then b := s; fi;
  fi;
  cache.(key) := b;
  return b;
end;
