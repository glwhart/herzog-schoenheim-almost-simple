# Tight bounds on J(S) − 1 for six simple groups (computed 2026-11-22)

Method: ClassicalMaximalsGeneric (GAP package ClassicalMaximals 1.1; classes C1–C9 including class S, claimed complete for dimensions ≤ 12 and tested against Bray–Holt–Roney-Dougal tables) gives representatives of all maximal subgroups of SL/SU(n,q), up to the full automorphism group. Each representative is mapped to PSL/PSU by its action on all projective points, so |M| is the order of the image in S. Then J(S) − 1 ≤ Σ over listed classes J(M)/[S:M] (duplicate classes under an outer automorphism have the same index and the same index set, so counting them twice only makes the bound larger). J(M) is bounded by recursion to depth 2: UB(M) = min(σ(|M|)/|M|, 1 + Σ_N UB(N)/[M:N]) over classes N of maximal subgroups of M from GAP's MaximalSubgroupClassReps, with σ(|M|)/|M| used when GAP cannot return them. These are upper bounds, not exact values (exact J(S) would need the full subgroup lattice recursion; not attempted).

Independent checks: (1) for L₃(13) and L₄(5), GAP's own MaximalSubgroupClassReps on the permutation group gives the same maximal orders and the same bound (files out_L3_13.txt, out_L4_5.txt). (2) For U₆(2), the 16 maximal orders from CTblLib's Maxes (ATLAS) are exactly the 16 orders from ClassicalMaximals (checked as multisets; out_ct.txt). (3) MaximalSubgroupClassReps did not finish for L₃(16), L₄(4), U₄(4) (out of memory after 7 minutes for U₄(4)) and fails for U₆(2) (needs AtlasRep data), so no GAP-native cross-check exists for those three beyond (2). CTblLib has no table of marks or maxes for L₃(13), L₃(16), L₄(4), L₄(5), U₄(4).

Worth noting: the earlier exc2.tsv numbers for L₃(16) and L₄(4) were looser because they used σ(|M|)/|M| only (and added a class-S allowance). The ClassicalMaximals list already includes class S (the L₃(4), PSU(3,4) types for L₃(16); A₈ and PSU(4,2) for L₄(4)), so that allowance is not needed.

## Summary

| S | requirement (J−1 <) | bound on J(S) − 1 | number of classes | result |
|---|---|---|---|---|
| L₃(13) | 1/4 | 0.02995 (4045625/135089136) | 8 | PASS |
| L₃(16) | 1/8 | 0.01180 (131389/11138400) | 8 | PASS |
| L₄(4) | 1/3 | 0.05770 (4745659/82252800) | 8 | PASS |
| L₄(5) | 1/4 | 0.02156 (1303591/60450000) | 13 | PASS |
| U₄(4) | 1/3 | 0.01035 (10537147/1018368000) | 7 | PASS |
| U₆(2) | 1/4 | 0.01055 (48498551/4598415360) | 16 | PASS |

## L₃(13)

|S| = 270178272. Requirement: J(S) − 1 < 1/4. Bound: **0.02995** = 4045625/135089136. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 1476384 | 183 | 2.73564 (504857/184548) | 3.24989 |
| 1476384 | 183 | 2.73564 (504857/184548) | 3.24989 |
| 288 | 938119 | 2.84375 (91/32) | 2.84375 |
| 183 | 1476384 | 1.35519 (248/183) | 1.35519 |
| 72 | 3752476 | 2.70833 (65/24) | 2.70833 |
| 2184 | 123708 | 1.87363 (341/182) | 3.07692 |
| 2184 | 123708 | 1.87363 (341/182) | 3.07692 |
| 2184 | 123708 | 1.87363 (341/182) | 3.07692 |

## L₃(16)

|S| = 1425715200. Requirement: J(S) − 1 < 1/8. Bound: **0.01180** = 131389/11138400. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 5222400 | 273 | 1.58820 (8294239/5222400) | 3.50075 |
| 5222400 | 273 | 1.58820 (8294239/5222400) | 3.50075 |
| 450 | 3168256 | 2.68667 (403/150) | 2.68667 |
| 273 | 5222400 | 1.64103 (64/39) | 1.64103 |
| 20160 | 70720 | 1.46706 (3697/2520) | 3.93095 |
| 62400 | 22848 | 1.05812 (1693/1600) | 3.53321 |
| 62400 | 22848 | 1.05812 (1693/1600) | 3.53321 |
| 62400 | 22848 | 1.05812 (1693/1600) | 3.53321 |

## L₄(4)

|S| = 987033600. Requirement: J(S) − 1 < 1/3. Bound: **0.05770** = 4745659/82252800. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 11612160 | 85 | 1.95361 (2268565/1161216) | 4.09685 |
| 2764800 | 357 | 3.67363 (253921/69120) | 3.67363 |
| 11612160 | 85 | 1.95361 (2268565/1161216) | 4.09685 |
| 21600 | 45696 | 3.61667 (217/60) | 3.61667 |
| 40800 | 24192 | 2.81897 (19169/6800) | 3.44647 |
| 20160 | 48960 | 1.89504 (9551/5040) | 3.93095 |
| 979200 | 1008 | 1.17704 (576277/489600) | 3.78553 |
| 25920 | 38080 | 1.38410 (8969/6480) | 3.55718 |

## L₄(5)

|S| = 7254000000. Requirement: J(S) − 1 < 1/4. Bound: **0.02156** = 1303591/60450000. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 46500000 | 156 | 1.22362 (56898529/46500000) | 3.38705 |
| 9000000 | 806 | 3.58285 (32245681/9000000) | 3.58285 |
| 46500000 | 156 | 1.22362 (56898529/46500000) | 3.38705 |
| 28800 | 251875 | 3.56823 (6851/1920) | 3.56823 |
| 46800 | 155000 | 3.38996 (3173/936) | 3.73722 |
| 5760 | 1259375 | 2.82344 (1807/640) | 3.45312 |
| 5760 | 1259375 | 2.82344 (1807/640) | 3.45312 |
| 4680000 | 1550 | 1.06350 (2488591/2340000) | 3.85727 |
| 4680000 | 1550 | 1.06350 (2488591/2340000) | 3.85727 |
| 14400 | 503750 | 2.96986 (21383/7200) | 3.55424 |
| 14400 | 503750 | 2.96986 (21383/7200) | 3.55424 |
| 15600 | 465000 | 1.74179 (6793/3900) | 3.44974 |
| 15600 | 465000 | 1.74179 (6793/3900) | 3.44974 |

## U₄(4)

|S| = 1018368000. Requirement: J(S) − 1 < 1/3. Bound: **0.01035** = 10537147/1018368000. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 921600 | 1105 | 3.58178 (3300973/921600) | 3.58178 |
| 3133440 | 325 | 1.74283 (182035/104448) | 3.67014 |
| 312000 | 3264 | 1.28547 (100267/78000) | 3.55600 |
| 36000 | 28288 | 3.54900 (3549/1000) | 3.54900 |
| 3000 | 339456 | 3.12000 (78/25) | 3.12000 |
| 24480 | 41600 | 3.44681 (14063/4080) | 3.61324 |
| 979200 | 1040 | 1.17704 (576277/489600) | 3.78553 |

## U₆(2)

|S| = 9196830720. Requirement: J(S) − 1 < 1/4. Bound: **0.01055** = 48498551/4598415360. Result: PASS.

| order of M | index [S:M] | J(M) ≤ (depth-2 recursion) | σ(|M|)/|M| |
|---|---|---|---|
| 13271040 | 693 | 1.47836 (19619393/13271040) | 3.58513 |
| 13271040 | 693 | 1.47836 (19619393/13271040) | 3.58513 |
| 1474560 | 6237 | 3.46661 (56797/16384) | 3.46661 |
| 10321920 | 891 | 1.56820 (9635/6144) | 3.96184 |
| 13685760 | 672 | 1.04792 (14341561/13685760) | 3.91997 |
| 155520 | 59136 | 3.58102 (1547/432) | 3.58102 |
| 93312 | 98560 | 2.98691 (92905/31104) | 2.98691 |
| 40320 | 228096 | 2.05583 (82891/40320) | 3.94643 |
| 1451520 | 6336 | 1.34176 (649199/483840) | 4.09335 |
| 1451520 | 6336 | 1.34176 (649199/483840) | 4.09335 |
| 1451520 | 6336 | 1.34176 (649199/483840) | 4.09335 |
| 443520 | 20736 | 1.16882 (103679/88704) | 4.30519 |
| 443520 | 20736 | 1.16882 (103679/88704) | 4.30519 |
| 443520 | 20736 | 1.16882 (103679/88704) | 4.30519 |
| 6531840 | 1408 | 1.70555 (2785093/1632960) | 4.10437 |
| 6531840 | 1408 | 1.70555 (2785093/1632960) | 4.10437 |
| 6531840 | 1408 | 1.70555 (2785093/1632960) | 4.10437 |

U₄(4): Out = C₄, |Ind(C₄)| = 3, so the requirement is < 1/3. U₆(2): Out = S₃, max |Ind| over subgroups of S₃ is 4, so the requirement is < 1/4 (as used in the table above); it passes. All six bounds are below 0.06, far under every requirement.

Files: raw/cm_*.txt (ClassicalMaximals runs), raw/out_*.txt (GAP-native runs and CTblLib check); scripts tight.g, tight_cm.g, tight_run.g, ct.g, run.jl, *.sbatch (also in ~/hs/tight on the cluster).

# Addendum: L₄(7), L₄(8), L₉(2)

Same method (ClassicalMaximalsGeneric, images on projective points). For L₄(7) and L₄(8) the depth-1 and depth-2 recursions for J(M) ran out of memory or time (a large parabolic subgroup), so the bounds below use J(M) ≤ σ(|M|)/|M| (depth 0). For L₉(2) both depth 0 and depth 1 finished. MaximalSubgroupClassReps was not attempted, so these rest on the ClassicalMaximals completeness claim (dimension ≤ 12).

Out groups: L₉(2): Out = C₂ (graph), requirement < 1/2. L₄(8): d = gcd(4,7) = 1, field automorphisms C₃, graph C₂, so Out = C₆, max |Ind| = 4, requirement < 1/4. L₄(7): d = gcd(4,6) = 2, no field automorphisms, so by my count Out = C₂ × C₂ (order 4, max |Ind| = 3, requirement < 1/3); the coordinator's D₈ (requirement < 1/4) is the stricter, and is used here. Both pass.

| S | requirement (J−1 <) | bound on J(S) − 1 | classes | result |
|---|---|---|---|---|
| L₄(7) | 1/4 | 0.02027 (733975447/36212362200) | 12 | PASS |
| L₄(8) | 1/4 | 0.01255 (108411346319/8639632834560) | 8 | PASS |
| L₉(2) depth 0 | 1/2 | 0.01885 (1883528789673527140381/99944615719028234649600) | 12 | PASS |
| L₉(2) depth 1 | 1/2 | 0.00433 (3031344660971777825971/699612310033197642547200) | 12 | PASS |

### L₄(7): maximal classes

| order of M | index | J(M) ≤ |
|---|---|---|
| 5793977952 | 400 | 3.61172 |
| 813189888 | 2850 | 3.45003 |
| 5793977952 | 400 | 3.61172 |
| 2592 | 894132400 | 2.94097 |
| 677376 | 3421425 | 3.44335 |
| 940800 | 2463426 | 3.83902 |
| 276595200 | 8379 | 4.17493 |
| 276595200 | 8379 | 4.17493 |
| 112896 | 20528550 | 3.35398 |
| 117600 | 19707408 | 3.78643 |
| 25920 | 89413240 | 3.55718 |
| 25920 | 89413240 | 3.55718 |

### L₄(8): maximal classes

| order of M | index | J(M) ≤ |
|---|---|---|
| 59074412544 | 585 | 3.41511 |
| 7283146752 | 4745 | 3.48414 |
| 59074412544 | 585 | 3.41511 |
| 8232 | 4198072320 | 2.91545 |
| 3556224 | 9717760 | 3.47054 |
| 4717440 | 7325696 | 4.39530 |
| 20160 | 1714212864 | 3.93095 |
| 1056706560 | 32704 | 4.49078 |

### L₉(2) depth 1: maximal classes

| order of M | index | J(M) ≤ |
|---|---|---|
| 1369104324918194995200 | 511 | 1.05354 |
| 16107109704919941120 | 43435 | 4.35091 |
| 887793448302673920 | 788035 | 2.92560 |
| 211379392453017600 | 3309747 | 2.81223 |
| 211379392453017600 | 3309747 | 2.81223 |
| 887793448302673920 | 788035 | 2.92560 |
| 16107109704919941120 | 43435 | 4.35091 |
| 1369104324918194995200 | 511 | 1.05354 |
| 28449792 | 24591122143641600 | 3.48244 |
| 346139136 | 2021188121395200 | 2.73058 |
| 56448 | 12393925560395366400 | 2.85913 |
| 120960 | 5783831928184504320 | 4.04762 |
