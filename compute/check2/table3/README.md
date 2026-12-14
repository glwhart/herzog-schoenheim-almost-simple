# Second computation: Table 3 of paper 1 (simple groups above 10^7)

This folder is an independent recomputation of Table 3 of paper 1 (§7.2, label `tab-exc`) and of the two
claims in the paragraphs after it. It was written from the paper's text and published data, without
opening the first computation's programs (`hs/compute/simple/`, `hs/compute/tight/`, `hs/compute/sort/`,
`hs/ideas/`). It reuses two things from the earlier second computation in `../simple/`, its `lib.g`
(copied here, changes listed below) and its exact subgroup indices of the simple groups of order at most
10^7 (`../simple/check2_task1.csv`). The paper's numbers were read only after ours were final.

For a finite group X, Ind(X) is the set of indices of its subgroups and J(X) is the sum of 1/m over m in
Ind(X). The "need" value of S is 1/max |Ind(X)| over the subgroups X of Out(S). Table 3 claims an upper
bound on J(S) − 1 below the need value for each of 18 groups.

## Result (1 December 2026)

**No disagreement with the paper.** Out(S) and the need value agree for all 18 groups. The five exact values
agree with the paper's decimals, and we also have exact values for L3(13) and L3(16), where the paper
gives bounds. Every one of our upper bounds is below the need value, and below the
paper's own bound for the same group, so each bound in the paper is a valid upper bound as well.

| S | Out(S) | need | ours | ratio | paper | maxes checked against |
|---|---|---|---|---|---|---|
| L3(8) | C6 | 1/4 | 0.01972 exact (81275/4120704) | 0.0789 | 0.0197 (exact) | CTblLib |
| L3(9) | C2 x C2 | 1/3 | 0.02685 exact (76007/2830464) | 0.0806 | 0.0269 (exact) | CTblLib |
| L3(11) | C2 | 1/2 | 0.01601 exact (3401641/212427600) | 0.0320 | 0.0160 (exact) | CTblLib |
| L3(13) | S3 | 1/4 | 0.01094 exact (2954633/270178272) | 0.0437 | 0.0300 | Magma (../magma) |
| L3(16) | C4 x S3 | 1/8 | 0.00503 exact (448559/89107200) | 0.0403 | 0.0118 | Magma (../magma) |
| L4(4) | C2 x C2 | 1/3 | 0.04860 | 0.1458 | 0.0577 | Magma (../magma) |
| L4(5) | D8 | 1/4 | 0.01214 | 0.0486 | 0.0216 | Magma (../magma) |
| L5(3) | C2 | 1/2 | 0.02441 | 0.0488 | 0.0731 | Magma (../magma) |
| L5(4) | C2 x C2 | 1/3 | 0.00848 | 0.0254 | 0.0281 | Magma (../magma) |
| L6(2) | C2 | 1/2 | 0.03767 | 0.0753 | 0.145 | CTblLib |
| L6(3) | C2 x C2 | 1/3 | 0.00444 | 0.0133 | 0.0242 | Magma (../magma) |
| L6(4) | D12 | 1/6 | 0.00151 | 0.0090 | 0.0075 | Magma (../magma) |
| L7(2) | C2 | 1/2 | 0.01686 | 0.0337 | 0.0358 | CTblLib |
| L8(2) | C2 | 1/2 | 0.00814 | 0.0163 | 0.0349 | Magma (../magma) |
| O8+(2) | S3 | 1/4 | 0.02354 exact (1366937/58060800) | 0.0942 | 0.0235 (exact) | CTblLib |
| O8+(3) | S4 | 1/8 | 0.00245 | 0.0196 | 0.0324 | CTblLib |
| O8-(2) | C2 | 1/2 | 0.02339 exact (461693/19740672) | 0.0468 | 0.0234 (exact) | CTblLib |
| S8(2) | 1 | 1 | 0.03396 | 0.0340 | 0.087 | CTblLib |

Columns. "Out(S)" is from the standard description of the automorphism groups of groups of Lie type and was
confirmed by GAP's `AutomorphismGroup` (see below). "need" is 1/max |Ind(X)| over X ≤ Out(S). "ours" is
the exact J(S) − 1 where marked, otherwise our upper bound. "ratio" is our value times max |Ind(X)|, the
left side of the paper's condition (eq-tau) with τ(|Out(S)|) replaced by max |Ind(X)|. The condition needs
it below 1. "paper" is the paper's Table 3 entry.

* The first claim in the text after the table holds. The ratio is below 1 for all 18 groups, and in fact
  below 0.15. For every one of the 18 groups, Out(S) has a subgroup of each order dividing |Out(S)|, so
  max |Ind(X)| equals τ(|Out(S)|), and the condition also holds as first stated, with τ.
* The caption's statement that the closest case is L6(2), at under a third of its limit, is true of the
  paper's bounds (0.145 against 1/2). Our bound for L6(2) is 0.038, and with our numbers the largest ratio
  is 0.146, for L4(4) (our bound 0.0486 against the need value 1/3).

### The five groups named after the table

| S | order | Out(S) | our bound | maxes checked against |
|---|---|---|---|---|
| U4(4) | 1.02e+09 | C4 | 0.01279 | none |
| U6(2) | 9.20e+09 | S3 | 0.00874 | CTblLib |
| L4(7) | 2.32e+12 | C2 x C2 | 0.00551 | none |
| L4(8) | 3.46e+13 | C6 | 0.00449 | none |
| L9(2) | 7.00e+23 | C2 | 0.00399 | none |

The paper says that an upper bound computed the same way lies between 0.004 and 0.02 for these five. Ours
lie between 0.0040 and 0.013, so they agree with "at most 0.02". Our bound for L9(2), 0.00399, is just
below 0.004. That is no contradiction, since both numbers are upper bounds. But it does prove that
J(L9(2)) − 1 itself is below 0.004 (it is at least 1/511 ≈ 0.0020, from the point stabilizers of index
511). If the sentence in the paper is meant as a statement about J(S) − 1 rather than about the computed
bounds, "below 0.02" would be the accurate wording.

## How

GAP 4.16.1 through GAP.jl on the BYU cluster, as in `../simple/README.md`, started with `-A`. We load
ClassicalMaximals **1.2** and CTblLib, with `OnlyNeeded`. Version 1.2 (released 27 November 2026) was
unpacked from the GitHub release tarball into our cluster folder and is selected with `SetPackagePath`. The
scripts stop if another version loads. TomLib is never loaded, and GAP's automatic lookup of maximal
subgroups in TomLib or AtlasRep is switched off, as in `../simple/lib.g`.

### Out(S) and the need value (`out_formula.g`, `out_gap.g`)

`out_formula.g` builds Out(S) as a group from the standard description of the automorphisms of groups of
Lie type (Kleidman–Liebeck, Proposition 2.2.3 and Table 2.1.D).

* L_n(q), q = p^f, n ≥ 3: the diagonal automorphism δ of order gcd(n, q − 1), the field automorphism
  φ of order f and the graph automorphism γ of order 2, with φδφ⁻¹ = δ^p, γδγ⁻¹ = δ⁻¹ and φγ = γφ.
* U_n(q), q = p^f: δ of order gcd(n, q + 1) and φ of order 2f, with φδφ⁻¹ = δ^p.
* Out(O8+(2)) = S3, Out(O8+(3)) = S4, Out(O8−(2)) = C2 and Out(S8(2)) = 1.

For each subgroup X of Out(S) (one per conjugacy class) it counts the distinct indices of the subgroups of
X, and the need value is 1 over the largest count.

`out_gap.g` checks this without the formulas. It builds S from GAP's own SL, SU, Sp or Omega acting on
lines, computes `AutomorphismGroup(S)`, and takes the quotient by the inner automorphisms. Order, structure
(`StructureDescription` and `IdGroup`) and max |Ind(X)| agree with `out_formula.g` for all 23 groups. The
longest runs were L6(4) (25 minutes) and O8+(3) (14 minutes).

### Maximal subgroups

All maximal subgroups come from ClassicalMaximals 1.2, mapped to the simple group by the action on an
orbit of 1-spaces (all 23 groups are classical). We checked the lists three ways.

* Against the orders of the maximal subgroups in CTblLib, where CTblLib has them: L3(8), L3(9), L3(11),
  L6(2), L7(2), O8+(2), O8+(3), O8−(2), S8(2) and U6(2) at the top level, and L3(8), L3(9), L6(2),
  L7(2), U5(2), U6(2), O7(3), S6(3), S8(2), O8+(2), O8−(2) where they occur as composition factors of
  maximal subgroups of larger groups. The sets of orders agree in every case. (CTblLib sometimes lists
  one class where the package lists two classes swapped by an outer automorphism, for example the
  parabolic subgroups of L7(2), so we compare sets of orders, as `../simple/lib.g` does.)
* Against Magma's `ClassicalMaximals` (V2.29), using the orders recorded in `../magma/README.md`. For the
  nine groups there (L3(13), L3(16), L4(4), L4(5), L5(3), L5(4), L6(3), L6(4), L8(2)) the number of
  classes and the multiset of orders from version 1.2 are the same as Magma's. Five of them (L3(16),
  L4(4), L5(3), L5(4), L8(2)) also occur as composition factors inside larger groups.
* Version 1.2 gives the correct list for U3(8) (orders 10752, 1512, 216 three times, 162, 57, agreeing
  with CTblLib), where version 1.1 was wrong (`../simple/README.md`).

For U4(4), L4(7), L4(8), L9(2), and for S4(7), S4(8), S6(4) where they occur inside larger groups, no
second source was available. The bounds are not sensitive to a small class being missing. A missing
class of maximal subgroups of order m and index k = |S|/m would raise the bound by at most σ(m)/|S| =
(σ(m)/m)/k, and σ(m)/m is below 8 for every m below 10^23 (Robin's inequality). So only a missing class
of index below a few thousand could change a bound in its third decimal place, and the subgroups of small
index are the reducible ones (stabilizers of subspaces), which the package builds directly.

### Exact values (`run_exact.g`)

We compute Ind(S) exactly by the recursion of `../simple/lib.g`. The set of subgroup orders of X is {|X|}
together with the union of those of its maximal subgroups, with maximal subgroups of the simple groups from
ClassicalMaximals 1.2 (or the alternating groups library) and of all other groups from GAP's
`MaximalSubgroupClassReps`. We did this for the five groups where the paper gives exact values, and tried
it for L3(13), L3(16), L4(4) and L4(5). L3(13) finished in under a minute and L3(16) in 37 minutes. For
L4(4) and L4(5) the recursion had not finished after 40 minutes and we stopped it, so their entries are
bounds.

### Upper bounds (`bound.g`, `run_bound.g`)

J(S) − 1 is the sum of d/|S| over the subgroup orders d < |S|. Every proper subgroup lies in a maximal
subgroup, so these orders are the union, over the classes of maximal subgroups M, of the subgroup orders
of M. For each M we compute a set of integers that is guaranteed to contain every subgroup order of M, and
we bound J(S) − 1 by the sum of d/|S| over the union of these sets. The union counts each order once,
whereas the bound J(S) − 1 ≤ Σ_M J(M)/[S:M] used in the paper counts an order once for each M that has
a subgroup of that order. With the same sets, the union is never larger than the sum. We also report the sum
(column `sumbound_d1_dec` of `table3_check.csv`).

The set for M rests on this fact. If N is a normal subgroup of M and H ≤ M, then |H| = |H ∩ N|·|HN/N|,
where H ∩ N is a subgroup of N and HN/N a subgroup of M/N. Applied along a composition series of M, every
subgroup order of M is a product of one subgroup order of each composition factor. For a factor of prime
order p the orders are 1 and p. For a nonabelian simple factor T we use

* the exact subgroup orders of T, from `../simple/check2_task1.csv`, when |T| ≤ 10^7 (the factor is
  identified by its order, and when two simple groups have the same order the union of their sets is used);
* for larger T, either all divisors of |T| (we call this the bound "at level 0"), or |T| together with the
  sets just described for the maximal subgroups of T, taken from ClassicalMaximals 1.2 with all divisors
  for their own large simple factors ("at level 1"). When the order does not determine T, as for O7(3) and
  S6(3), the union over both groups is used.

A solvable M gets all divisors of |M|. The table reports the level-1 bound. The level-0 bound is in
`table3_check.csv` and is also below every need value.

Tests of the bound code: (a) for all 90 alternating and classical simple groups of order at most 10^7
(`test_bound_small.g`), the level-0 bound is at least the exact J(S) − 1 of `../simple/`; (b) for the
seven groups with exact values here, the bound is above the exact value; (c) rerunning all 23 bound jobs
with the final code gave identical numbers.

## Files

* `lib.g`: copy of `../simple/lib.g`. Changes: ClassicalMaximals 1.2 loaded from our folder, the
  orthogonal series D (O+) and 2D (O−) passed to the package, AtlasRep folder moved (not used here).
* `bound.g`, `run_bound.g`: the upper bounds, one array task per group.
* `run_exact.g`: exact values by recursion.
* `tasks.g`: the 23 groups, with orders from the order formulas (each constructed group is checked against
  them, and against GAP's identification of the simple group).
* `out_formula.g`, `out_gap.g`: Out(S) and the need values.
* `small_simple.g`, `make_small_simple.py`: the exact Ind(S) of the simple groups of order at most 10^7,
  from `../simple/check2_task1.csv`.
* `test_bound_small.g`: test (a) above.
* `probe_sources.g`: login-node query of which groups have maximal subgroups in CTblLib and AtlasRep.
* `*.sbatch`: Slurm scripts. `collect.py` writes `table3_check.csv` from `results/`.
* `results/`: the raw output files.

Cluster folder: `/nobackup/autodelete/usr/$USER/hs_check2_table3/` (scripts, `pkg/` with
ClassicalMaximals 1.2, `gapsh/`, `results/`, `logs/`). It is on autodelete storage, and the files here
hold everything needed.

## Slurm jobs and CPU time

| job | what | CPU hours |
|---|---|---|
| 15925582, 15925583 | first test of `run_bound.g` and `run_exact.g` on L3(8) (the exact one stopped at a naming error, fixed) | 0.02 |
| 15925585 | `out_formula.g` | 0.01 |
| 15925586 | `run_bound.g`, all 23 groups (L6(3), O8+(3), S8(2) stopped at two naming problems, fixed in 15925820 and 15925888) | 0.21 |
| 15925820, 15925888 | `run_bound.g` for those three groups after the fixes | 0.05 |
| 15925933 | `run_bound.g`, all 23 groups again with the final code (the numbers used; identical to the earlier runs) | 0.23 |
| 15925587 | `run_exact.g` for L3(8), L3(9), L3(11), L3(13), L3(16), L4(4), L4(5), O8+(2), O8−(2) (L4(4), L4(5) stopped after 40 minutes) | 2.48 |
| 15925618, 15925867 | `out_gap.g`, all 23 groups | 1.26 |
| 15925961 | `test_bound_small.g` | 0.01 |
| | total | 4.27 |

The login-node query `probe_sources.g` and the download of ClassicalMaximals 1.2 ran on the login node and
took under a minute.

## Follow-up in the paper (main session, 1 Dec 2026)

- "gives values of J(S) − 1 between 0.004 and 0.02" now reads "upper bounds on J(S) − 1", since the bound
  here shows J(L9(2)) − 1 < 0.004.
- The paper's L5(3) 0.0731 and L5(4) 0.0281 are the first computation's ClassicalMaximals sums plus a
  cautious allowance for class S (`hs/ideas/05-almost-simple-all.md`), so they are valid upper bounds; no change.
- Caption "closest case L6(2)" refers to the paper's own bounds; no change.

