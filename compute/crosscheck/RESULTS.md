# Cross-check of the quoted data against GAP (30 Nov 2026)

Run on the BYU cluster (`~/hs/crosscheck`), GAP 4.16.1 through GAP.jl with the environment
pinned in `compute/env`, ClassicalMaximals 1.1, CTblLib 1.3.11. Scripts: `cm.g`, `native.g`, `exc.g`;
job files `*.sbatch`; raw output `out/`; comparison `compare.py` (its output is `compare_output.txt`).
Status when written: the ClassicalMaximals and exceptional jobs are finished; the job using GAP's own
maximal subgroups (`native`) finished 77 of 172 groups; all ten array tasks then ran out of memory (job 15891527), so the larger groups have no result from this route.

## What was compared

The proof quotes, for simple classical groups, the order, the smallest index m₁ (Kleidman–Liebeck Table
5.2.A), |Out(S)| (Table 5.1.A), and the constant C with ℓ ≤ C + π(f) for the number ℓ of isomorphism types
of maximal subgroups (Garonzi–Margolis Table 3). These are in `ideas/as_bounds/families.py`.

1. `cm.g`: for every valid classical group with n ≤ 12 and q ≤ 1024 (n = 2), q ≤ 64 (n = 3, 4), q ≤ 16
   (n ≥ 5), the maximal subgroups from ClassicalMaximals. 601 groups requested, 589 returned.
2. `native.g`: for the classical groups of order at most 2·10⁸, GAP's MaximalSubgroupClassReps and
   AutomorphismGroup. This does not use ClassicalMaximals.
3. `exc.g`: maximal subgroups of small exceptional groups from the character table library.

## Results

| check | groups | mismatches |
|---|---|---|
| order formula vs ClassicalMaximals | 584 | 0 |
| smallest index m₁ vs ClassicalMaximals | 584 | 0 |
| distinct maximal orders ≤ C + π(f) (necessary for GM Table 3) | 584 | 0 |
| (J(S) − 1)·max(2, τ(\|Out S\|)) < 1 with J(S) − 1 ≤ Σ σ(m)/\|S\| over distinct maximal orders m | 501 of order > 10⁷ | 0 |
| order, m₁, maximal orders: GAP's own vs formulas and vs ClassicalMaximals | 77 | 0 |
| \|Out(S)\| vs GAP's AutomorphismGroup | 77 | 0 |

- The bound in the fourth row uses no constant from Garonzi–Margolis and no index formula. Its largest
  value is 0.293, for O₈⁺(2). All 18 groups of the paper's Table 3 that lie in the range pass it.
- GM Table 3 is confirmed only as far as counting can go. For 158 groups the number of distinct orders is
  at most C + π(f) but the number of classes is larger, so the number of isomorphism types is not decided.
  For the 7-dimensional orthogonal groups the number of distinct orders equals C = 12 exactly.
- Exceptional groups with a complete list in CTblLib (Sz(8), Sz(32), G₂(3), G₂(4), G₂(5), ³D₄(2), F₄(2),
  ²F₄(2)′): m₁ agrees with GM Table 5 and the number of classes is at most C + log₂log₂q in each case.
  No complete list is available for R(27), ³D₄(3), ²F₄(8), E₆(2), ²E₆(2), and there is no table for E₇(2).

## A defect in ClassicalMaximals 1.1 (unitary groups, subfield class)

For SU(n, q) with q = q₀^r and r an odd prime, the subfield subgroups (Aschbacher class C₅) come back with
the order of SL(n, q₀) where SU(n, q₀) is expected (`dbg2.out`, `dbg3.out`):

| group | C₅ order returned | \|SL(n, q₀)\| | \|SU(n, q₀)\| |
|---|---|---|---|
| SU(3, 8) | 168 | 168 | 216 |
| SU(3, 27) | 5616 | 5616 | 6048 |
| SU(3, 125) | 372000 | 372000 | 378000 |
| SU(5, 8) | 9999360 | 9999360 | 13685760 |

Two independent signs that this is wrong. GAP's own computation for U₃(8) gives maximal subgroups of
orders 57, 162, 216, 1512, 10752, where ClassicalMaximals gives 56 in place of 216. And for SU(3, 32),
SU(3, 64), SU(4, 32), SU(5, 8), SU(6, 8) and others the returned order does not divide |SU(n, q)|. Twelve
unitary groups failed for this reason (q = 8, 32, 64) or, for U₁₁(13), because GAP has no Conway polynomial
for 13²². Five more unitary rows (q = 27) were set aside in `compare.py`.

Consequences for paper 1. None of the groups for which the paper uses ClassicalMaximals is affected: they
are linear groups, plus U₄(4) and U₆(2), which have no subfield subgroup of odd degree, and U₆(2) was
checked against the ATLAS list. But the sentence "its authors state that the list is complete in dimension
at most 12 ... We rely on that statement" should not stand as written. Not reported upstream.

## Other failures

GAP's MaximalSubgroupClassReps failed for L₂(p) with p prime between 127 and 229 (23 groups so far), and
crashed Julia in one interactive test. Cause not investigated. These groups are covered by the
ClassicalMaximals rows, which agree with the formulas.

## Not covered by any of this

- The 14 groups with q = 2 and 13 ≤ n ≤ 16 (ClassicalMaximals stops at dimension 12).
- Exceptional groups without a complete list of maximal subgroups in CTblLib.
- The isomorphism-type count of GM Table 3 where counting orders does not decide it.
