# Second computation: subgroup indices of the simple groups (paper 1)

This folder is an independent recomputation of two sets of numbers that paper 1
uses, written without opening the programs in `hs/compute/simple/`. Only the
result files `hs/compute/simple/table.csv` and `table_sporadic.csv` were read,
and only after all numbers here had been computed.

For a finite group X, Ind(X) is the set of indices [X:H] of its subgroups and
J(X) is the sum of 1/m over m in Ind(X). We compute the set of subgroup
orders O(X) = {|H| : H ≤ X}, so that Ind(X) = {|X|/d : d in O(X)}.

* **Task 1.** Ind(S) and J(S) − 1, exactly, for the 97 nonabelian simple groups
  of order at most 10^7 (GAP's `AllSmallNonabelianSimpleGroups([1..10^7])`
  returns 97) and for M23, M24, J3, HS, McL.
* **Task 2.** For each S of order at most 10^7 and each G with S ≤ G ≤ Aut(S)
  (one G per conjugacy class of subgroups of Out(S)), the value
  T(G) = Σ over l in Ind(S), l > 1, of #{h in Ind(G/S) : h·l in Ind(G)} / l.

## Result (1 December 2026)

**No disagreement with the first computation.** `compare.py` makes 127
comparisons for Task 1 and 1015 for Task 2, and all of them agree.

* Task 1: 102 groups (the 97, plus M23, M24, J3, HS, McL). J(S) agrees exactly
  (as a rational) with `table.csv` for all 97, and order, J and the number of
  indices agree with `table_sporadic.csv` for all 10 groups in it (M11, M12,
  M22, M23, M24, J1, J2, J3, HS, McL).
* Task 2: 251 groups G (97 with G = S, 154 with G ≠ S), the same 251 as in
  `table.csv`, with the same (S, |G|, structure of G/S) in each case, the same
  |Out(S)| for all 97 S, the same |Ind(G/S)|, the same crude bound
  |Ind(G/S)|·(J(S) − 1), and the same status for every G.
* T(G) ≥ 1 for exactly three groups: S5 (43/30), S6 (11/10) and Aut(A6)
  (17/12). The next largest value is PGL(2,7) = L3(2).2 with 19/21. The other
  two extensions A6.2 (PGL(2,9) and M10) have 13/15.
* `table.csv` states the sharp value only for the 6 groups whose crude bound
  is at least 1 (S5, PGL(2,7), the three A6.2, Aut(A6)). Our exact values
  agree with those 6 decimals. For the other 245 groups the table has no
  sharp value to compare, only the crude bound; for each of them our exact
  T(G) is at most that bound and below 1, which agrees with the status
  COVERED. All 251 exact values of T(G) are in `check2_task2.csv`.

## How

GAP 4.16.1, run through GAP.jl 0.17.11 (`gap.sh` made by `GAP.create_gap_sh`)
on the BYU cluster, started with `-A` so that no package is loaded unless we
ask for it. We load ClassicalMaximals 1.1 (which pulls in recog, AtlasRep,
forms, genss, orb, factint) and CTblLib, all with `OnlyNeeded`. The table of
marks library TomLib is never loaded (the scripts stop if it is), and GAP's own
automatic lookup of maximal subgroups in TomLib or AtlasRep
(`TomDataMaxesAlmostSimple`) is switched off, so the only data used are the
ones named below.

### Task 1: recursion over maximal subgroups (`lib.g`, `task1.g`)

O(X) = {|X|} ∪ the union of O(M) over representatives M of the conjugacy
classes of maximal subgroups of X. The maximal subgroups come from:

| groups | source |
|---|---|
| alternating groups | GAP's `MaximalSubgroupsSymmAlt` (intransitive, imprimitive, and the primitive groups library) |
| L_n(q), U_n(q), S_2n(q) | the ClassicalMaximals package (explicit constructions of the Aschbacher classes), mapped to the simple group by the action on an orbit of 1-spaces; for L_2(q) through GAP's wrapper, which adds the two classes of SL(2,5) if the package leaves them out |
| U_3(8) | built by hand, because ClassicalMaximals 1.1 is wrong for it (see below) |
| M11, M12, J1, M22, J2, Sz(8) | no maximal subgroups needed: GAP's own subgroup lattice (cyclic extension method) |
| G2(3), M23, M24, J3, HS, McL | the straight-line programs for all maximal subgroups in AtlasRep (files downloaded beforehand with `atlas_download.g`; compute nodes have no internet) |
| every group that is not simple | GAP's `MaximalSubgroupClassReps` |

Shortcuts, all theorems: a supersolvable group has a subgroup of every order
dividing its order; every prime power dividing |X| is a subgroup order
(Sylow); a solvable group has a Hall subgroup for every set of primes. A
maximal subgroup is skipped when every divisor of its order is already known
to be a subgroup order. Results are memoized by `IdGroup` (orders up to 2000)
and by the isomorphism type of each nonabelian simple group.

Every list of maximal subgroups of a simple group is checked against the
orders of the maximal subgroups recorded in CTblLib, where CTblLib has them.
They agree for every group except U3(8). For SU(3,8), ClassicalMaximals 1.1
returns three subgroups of order 168 defined over GF(2) in place of the
subfield subgroups (normalizers of SU(3,2), image 3^2:2A4 of order 216 in
U3(8)), and its Borel subgroup is not inside the same SU(3,8) as the other
classes, so that together they generate SL(3,64). For U3(8) we therefore use
GAP's SU(3,8) on its 513 isotropic points: the point stabilizer (the Borel
subgroup), the three package classes that do lie in GAP's SU(3,8), and the
normalizer of the image of SU(3,2). The orders then agree with CTblLib
(10752, 1512, 216, 162, 57). The full lattice of U3(8) in Task 2 checks the
result independently.

### Task 2 (`task2.g`)

Aut(S) comes from GAP's `AutomorphismGroup`, as a permutation group P with
socle S; |Out(S)| is checked against the standard formulas. For each
conjugacy class of subgroups B of Out(S) = P/S, G is the preimage of B.

Subgroup orders of G. For H ≤ G let K = H ∩ S. Then H ≤ N_G(K), H meets
N_S(K) in K, and H/K is a complement to N_S(K)/K in L/K, where L is the
preimage in N_G(K) of a subgroup a of N_G(K)/N_S(K) (which embeds in G/S).
Conversely each such complement gives a subgroup of order |K|·|a|. So
O(G) = { |K|·|a| : K runs over representatives of the S-classes of subgroups
of S, a ≤ N_G(K)/N_S(K), and N_S(K)/K has a complement in the preimage of a,
modulo K }. This is `OrdersViaNormal`; it needs only GAP's
`ComplementClassesRepresentatives`.

The representatives K come from two routes:

1. the full subgroup lattice of S, by GAP's cyclic extension method
   (`task2.sbatch`, results in `results/`);
2. the subgroup classes of the maximal subgroups of S from Task 1, with each
   maximal subgroup conjugated by representatives of Out(S) so that every
   S-class of maximal subgroups is met (`task2fm.sbatch`, `SUBS_FROM_MAXES`,
   results in `results_fm/`). Repetitions do no harm, since only orders are
   kept. (The runs in job 15919574 also removed conjugate repeats with a
   conjugacy test; that test was too slow for U3(8), so the script now
   removes only identical repeats, as in the U3(8) run 15920609.)

The lattice route is used where it finished: for 92 of the 97 groups. For
U4(3), G2(3), L2(251), L4(3), L5(2) the full lattice inside the
representation of Aut(S) was still running after about 90 minutes, when we
stopped it, and the maximal-subgroup route is used.

## Internal checks

* Ind(S) from Task 1 (maximal subgroups) equals Ind(S) from the full subgroup
  lattice of S for 96 of the 97 groups: 92 from the lattice route of Task 2,
  and U4(3), G2(3), L2(251), L4(3) from `lattice_check.g`. For L5(2) the
  full lattice had not finished after two hours and was stopped; for it, and
  for M23, M24, J3, HS, McL (too large for a lattice), Ind(S) rests on the
  maximal subgroups alone (whose orders agree with CTblLib).
* Ind(S) from Task 1 equals the union of the subgroup orders of its maximal
  subgroups computed by GAP's lattice code (the maximal-subgroup route of
  Task 2) for all 91 groups where that route applies.
* T(G) and the whole of Ind(G) are identical in the two routes of Task 2 for
  all 222 groups G (86 simple groups S, among them U3(8)) where both
  finished.
* `OrdersViaNormal` and GAP's `ExtendSubgroupsOfNormal` give the same subgroup
  orders for all 144 groups G with G ≠ S where the latter finished (it
  stalls on some, e.g. Aut(L2(49)) and L2(64).3).
* Repeating Task 2 from scratch (the check jobs redo the first pass) gives
  identical T(G) for all 92 simple groups where it finished.
* The orders of the maximal subgroups agree with CTblLib for every group where
  CTblLib knows them, except U3(8) as described above. CTblLib has no maxes
  for most L2(q) with q > 31; those are covered by the lattice checks.

Run time. Task 1: 102 jobs, 88 minutes of job time in all, the longest M24
(3.7 minutes). Task 2, maximal-subgroup route: at most 11.5 minutes per
simple group (L5(2)). Task 2, lattice route: up to 70 minutes per simple
group where it finished (U3(8) took 70 minutes); in `lattice_check.g` the lattices of
U4(3), G2(3), U3(8), L2(251), L4(3) took 49, 82, 38, 13 and 120 minutes.

## Files

* `lib.g`: the Task 1 machinery, shared by everything.
* `task1.g`, `task1.sbatch`: Task 1, one array task per group (1..97 in GAP's
  order of `AllSmallNonabelianSimpleGroups`, then 98..102 = M23, M24, J3, HS, McL).
* `task2.g`, `task2.sbatch`: Task 2 by the lattice route, one array task per S.
* `task2fm.sbatch`: Task 2 by the maximal-subgroup route.
* `task2check.sbatch`: repeats Task 2 and compares `OrdersViaNormal` with GAP's
  `ExtendSubgroupsOfNormal` (all subgroup classes of G).
* `lattice_check.g`, `lattice_check.sbatch`: the full lattice of one large
  simple group, as an extra check of Task 1 (jobs 15917453 and 15921104 ran
  the same code under the name `probe3.g`).
* `atlas_download.g`: run once on the login node.
* `parse.py`, `collect.py`: read the result files, run the internal checks,
  write `check2_task1.csv` and `check2_task2.csv`.
* `compare.py`: the comparison with `hs/compute/simple/table.csv` and
  `table_sporadic.csv`.
* `check2_task1.csv`, `check2_task2.csv`: our numbers.

Cluster folder: `/nobackup/autodelete/usr/$USER/hs_check2/simple/` (scripts,
`results/`, `results_fm/`, `logs/`, `atlasdata/`, `gapsh/`). It is on
autodelete storage; the CSV files here hold everything needed.

## Slurm jobs (BYU cluster)

| job | what |
|---|---|
| 15917139 | make `gapsh/gap.sh` |
| 15919024 | Task 1, array 1–102 (the results used) |
| 15919025 | Task 2, lattice route, array 1–97 |
| 15919574, 15919508, 15920609 | Task 2, maximal-subgroup route (15920609: U3(8) rerun after dropping a slow conjugacy test) |
| 15919316 | check jobs: `ExtendSubgroupsOfNormal`, and a repeat of Task 2 |
| 15917453, 15921104 | `lattice_check.g` |
| 15917251, 15917398, 15917516, 15917531, 15917980, 15918564, 15918816 | timing probes and debugging |
| 15917623, 15917706, 15917777, 15918655, 15918813, 15917685, 15917713, 15917778, 15918656, 15918918 | earlier runs, superseded after bug fixes (wrong handling of sporadic names, of S6(2) as series B, of Sz(8)/G2(3) parameters, U3(8), output line wrapping) |

The AtlasRep files were downloaded on the login node with `atlas_download.g`
(download only, no computation).
