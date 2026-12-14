# Table 3 maximal subgroups: GAP's ClassicalMaximals 1.1 against Magma's ClassicalMaximals

Run 1 Dec 2026 on the free Magma online calculator (https://magma.maths.usyd.edu.au/calc/, Magma V2.29-10,
60 s limit per run). Reason: the simple-group second check (`../simple/README.md`) found
that ClassicalMaximals 1.1 returns wrong subfield subgroups for U3(8), and Table 3 of paper 1 takes the
maximal subgroups of nine groups from that package. The package README says it is a "Translation of magma
`ClassicalMaximals` to GAP", so this check catches translation errors (like the U3(8) one) but not errors the
two implementations share. The Bray–Holt–Roney-Dougal book itself was not available through the BYU library.

Code (one or more groups per run; z = order of the centre, so the numbers are orders in the simple group):

```
SetColumns(0);
for X in [<"L",5,3>] do
  d:=X[2]; q:=X[3]; z:=Gcd(d,q-1);        // Gcd(d,q+1) for type "U"
  M:=ClassicalMaximals(X[1],d,q);
  print X, #M;
  print Sort([LMGOrder(H) div z : H in M]);
end for;
```

Magma output, read off the calculator page:

| S | classes | orders of the maximal subgroups in S | same as GAP (`../../simple/exc2.tsv`)? |
|---|---|---|---|
| L3(13) | 8 | 72, 183, 288, 2184, 2184, 2184, 1476384, 1476384 | yes |
| L3(16) | 8 | 273, 450, 20160, 62400, 62400, 62400, 5222400, 5222400 | yes |
| L4(4) | 8 | 20160, 21600, 25920, 40800, 979200, 2764800, 11612160, 11612160 | yes |
| L4(5) | 13 | 5760, 5760, 14400, 14400, 15600, 15600, 28800, 46800, 4680000, 4680000, 9000000, 46500000, 46500000 | yes |
| L5(3) | 8 | 605, 7920, 7920, 51840, 196515072, 196515072, 1965150720, 1965150720 | yes |
| L5(4) | 7 | 1705, 9999360, 13685760, 44590694400, 44590694400, 758041804800, 758041804800 | yes |
| L6(3) | 17 | 5616, 5616, 67392, 95040, 95040, 165888, 383292, 12130560, 13063680, 63078912, 169827840, 4585351680, 620791112448, 1910126499840, 1910126499840, 57781326620160, 57781326620160 | yes |
| L6(4) | 17 | 1209600, 3888000, 5503680, 7315660800, 9196830720, 14257152000, 20158709760 (×3), 4106059776000 (×3), 958878292377600, 3881174040576000 (×2), 264696069567283200 (×2) | yes |
| L8(2) | 10 | 812851200, 5922201600, 47377612800, 26635508121600, 55046716784640 (×2), 495420451061760 (×2), 20972799094947840 (×2) | yes |
| U3(8) | 7 | 57, 162, 216, 216, 216, 1512, 10752 | GAP package wrong here; Magma agrees with CTblLib |

Run times were 0.05 to 15 s per group. The comparison is of class counts and subgroup orders, not of the
subgroups themselves; the U3(8) error was visible in the orders (168 in place of 216).

Upstream: ClassicalMaximals 1.2 (released 27 Nov 2026) already fixes the U3(8) error (PRs #182 and #183,
merged 14 Nov 2026), so no bug report was filed.
