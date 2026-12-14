#############################################################################
##
##  tasks.g -- the 18 groups of Table 3 (tasks 1..18) and the five groups
##  named after it (19..23), as identification records for lib.g, with
##  their orders from the standard order formulas.
##
#############################################################################

OrderL := function(n, q)
  return q^(n*(n-1)/2) * Product([2..n], i -> q^i - 1) / Gcd(n, q - 1);
end;
OrderU := function(n, q)
  return q^(n*(n-1)/2) * Product([2..n], i -> q^i - (-1)^i) / Gcd(n, q + 1);
end;
OrderS := function(n, q)   # PSp(n,q), n = 2m
  local m; m := n/2;
  return q^(m^2) * Product([1..m], i -> q^(2*i) - 1) / Gcd(2, q - 1);
end;
OrderOplus := function(n, q)   # P Omega+(n,q), n = 2m
  local m; m := n/2;
  return q^(m*(m-1)) * (q^m - 1) * Product([1..m-1], i -> q^(2*i) - 1)
         / Gcd(4, q^m - 1);
end;
OrderOminus := function(n, q)  # P Omega-(n,q), n = 2m
  local m; m := n/2;
  return q^(m*(m-1)) * (q^m + 1) * Product([1..m-1], i -> q^(2*i) - 1)
         / Gcd(4, q^m + 1);
end;

# [ name, series, parameter, order ]  (series and parameter as in GAP's
# DataAboutSimpleGroup: L = L_n(q) [n,q]; 2A = U_{n+1}(q) [n,q];
# C = S_{2m}(q) [m,q]; D = O+_{2m}(q) [m,q]; 2D = O-_{2m}(q) [m,q])
TASKS := [
  [ "L3(8)",  "L",  [3, 8],  OrderL(3, 8) ],
  [ "L3(9)",  "L",  [3, 9],  OrderL(3, 9) ],
  [ "L3(11)", "L",  [3, 11], OrderL(3, 11) ],
  [ "L3(13)", "L",  [3, 13], OrderL(3, 13) ],
  [ "L3(16)", "L",  [3, 16], OrderL(3, 16) ],
  [ "L4(4)",  "L",  [4, 4],  OrderL(4, 4) ],
  [ "L4(5)",  "L",  [4, 5],  OrderL(4, 5) ],
  [ "L5(3)",  "L",  [5, 3],  OrderL(5, 3) ],
  [ "L5(4)",  "L",  [5, 4],  OrderL(5, 4) ],
  [ "L6(2)",  "L",  [6, 2],  OrderL(6, 2) ],
  [ "L6(3)",  "L",  [6, 3],  OrderL(6, 3) ],
  [ "L6(4)",  "L",  [6, 4],  OrderL(6, 4) ],
  [ "L7(2)",  "L",  [7, 2],  OrderL(7, 2) ],
  [ "L8(2)",  "L",  [8, 2],  OrderL(8, 2) ],
  [ "O8+(2)", "D",  [4, 2],  OrderOplus(8, 2) ],
  [ "O8+(3)", "D",  [4, 3],  OrderOplus(8, 3) ],
  [ "O8-(2)", "2D", [4, 2],  OrderOminus(8, 2) ],
  [ "S8(2)",  "C",  [4, 2],  OrderS(8, 2) ],
  [ "U4(4)",  "2A", [3, 4],  OrderU(4, 4) ],
  [ "U6(2)",  "2A", [5, 2],  OrderU(6, 2) ],
  [ "L4(7)",  "L",  [4, 7],  OrderL(4, 7) ],
  [ "L4(8)",  "L",  [4, 8],  OrderL(4, 8) ],
  [ "L9(2)",  "L",  [9, 2],  OrderL(9, 2) ] ];

TaskId := function(t)
  return rec(series := t[2], parameter := t[3], shortname := t[1], name := t[1]);
end;
