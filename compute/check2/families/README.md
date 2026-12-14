# Second computation of the family-by-family scan in paper 1, §7.2

This folder rechecks, independently, the claim of §7.2 of `paper1/paper1.typ`. For every nonabelian
simple group S of order above 10⁷, the condition

    (𝒥(S) − 1) · τ(|Out(S)|) < 1

holds using only the explicit upper bounds of Garonzi and Margolis (arXiv:2509.25118v2, called GM
below), except for the 18 groups of Table 3 (label `tab-exc`).

The code was written from GM's paper (read in full from the arXiv v2 TeX source), from the paper's
text, and from standard facts about finite simple groups. Nothing under `hs/compute/simple`,
`hs/compute/tight`, `hs/compute/sort` or `hs/ideas` was opened. The paper's numbers were compared
only after the results below were final.

Run with `python3 scan.py` (Python 3, sympy, mpmath). It takes about 3.5 minutes of CPU time on
one core and writes `results/`.

## What is computed

For each group the code computes an upper bound on 𝒥(S) − 1, multiplies it by τ(|Out(S)|) (and,
for Lemma 7.1, by max(2, τ(|Out(S)|))), and reports the groups where the product is not below 1.

All bounds have the form of GM's Corollary 2.5. Let m₁ ≤ m₂ ≤ … be the indices of the maximal
subgroups taken one per isomorphism type, and let ℓ be the number of isomorphism types. Then

    𝒥(S) − 1 ≤ Σ_{i<n} F(|S|/mᵢ)/mᵢ + (ℓ − n + 1) · F(|S|/mₙ)/mₙ,

where F(x) = (e^γ + 1) · ln ln x is GM's bound for 𝒥(M) when |M| ≤ x (GM Lemma 2.3). We use n = 1
except where GM use n = 2 (L₂(q) and the Mathieu groups).

Every logarithm is evaluated in interval arithmetic (mpmath `iv`, 40 digits), and only the upper
end of each interval is used, so each reported number is a rigorous upper bound. Orders, indices,
counts and |Out(S)| are exact integers. The comparisons with 1 are made on the upper ends, so a
group counts as passing only if the product is provably below 1.

Per family:

- **Alternating groups Aₙ, n ≥ 11** (A₁₀ has order below 10⁷). GM Proposition 3.2 gives
  𝒥(Aₙ) < 4/3 for n ≥ 9, and Out = C₂, so the product is below 2/3.
- **Sporadic groups and the Tits group.** GM Table 1 (order, smallest one or two indices, ℓ),
  with n = 2 for M₂₃ and M₂₄ and n = 1 otherwise, as GM do. |Out| is 1 or 2.
- **L₂(q)**, every prime power q ≤ 2²⁰ with |L₂(q)| > 10⁷ (82 194 groups). GM's bound with n = 2,
  m₁ = q + 1, m₂ = q(q − 1)/2 for q = pᶠ with f odd (dihedral subgroup of order 2(q + 1)/d) and
  m₂ = √q (q + 1)/d for f even (subgroup PGL₂(√q)), d = gcd(2, q − 1), and ℓ ≤ 5 + π(f).
- **Classical groups of dimension 3 to 12** (types L, U, S, O, O⁺, O⁻ in ATLAS notation), every
  prime power q ≤ 4096 (20 479 groups). n = 1, ℓ ≤ C + π(f) with C from GM Table 3.
- **Exceptional groups** (Sz, ²G₂, G₂, ³D₄, F₄, ²F₄, E₆, ²E₆, E₇, E₈), every q ≤ 4096 (4238
  groups). n = 1, ℓ ≤ ⌊C + log₂log₂ q⌋ with C and m₁ from GM Table 5.
- **Classical groups of dimension 13 to 60**, every q ≤ 4096 (115 680 groups). The smaller of the
  bounds of GM Lemma 4.3 and GM Lemma 4.4. In Lemma 4.3 the number of distinct orders of the small
  maximal subgroups is bounded by q^{3δn}, or by the number of divisors of |S| when that is needed
  (computed for 15 groups, all of dimension at most 16 over fields of at most 16 elements, as GM do
  for dimension 13).
- **Beyond these ranges**, a bound that decreases in q (or in the dimension) is evaluated at the
  edge of the range, so it bounds the product for every larger group. See "Large q" below.

Here π(f) is the number of distinct prime divisors of f, where q = pᶠ.

## Standard facts used

- Orders: the usual order formulas, checked against known orders of 28 groups (L₃(11), U₄(4),
  O₈⁺(2), F₄(2), E₆(2), ²E₆(2) and others) in `scan.py`.
- |Out(S)|: diagonal × field × graph automorphisms. L_n(q): 2·gcd(n, q−1)·f (n ≥ 3); L₂(q):
  gcd(2, q−1)·f; U_n(q): gcd(n, q+1)·2f; PSp_{2m}(q): gcd(2, q−1)·f, except 2f for PSp₄(2ᶠ);
  Ω_{2m+1}(q): 2f; PΩ⁺_{2m}(q): gcd(4, qᵐ−1)·2f (·6f when m = 4); PΩ⁻_{2m}(q): gcd(4, qᵐ+1)·2f;
  exceptional as in GM and the standard tables. These reproduce every |Out| in Table 3.
- Smallest index m₁ of a proper subgroup: Kleidman–Liebeck Table 5.2.A for classical groups, GM
  Table 5 for exceptional groups. One correction is applied. For U_n(2) with n even, the stabilizer
  of a non-isotropic point has index 2ⁿ⁻¹(2ⁿ − 1)/3, below the isotropic-point index. This gives
  U₆(2): 672 (not 693), U₈(2): 10 880, U₁₀(2): 174 592, U₁₂(2): 2 795 520. The code also checks
  that every m₁ it uses is no larger than the index of explicit point or non-degenerate-point
  stabilizers.
- Isomorphisms removed: L₂(4) = L₂(5) = A₅, L₂(9) = A₆, L₂(7) = L₃(2), L₄(2) = A₈, PSp₄(3) =
  U₄(2), Ω_{2m+1}(2ᶠ) = PSp_{2m}(2ᶠ), and the low-dimensional orthogonal groups. As a check on the
  enumeration, it finds exactly 97 nonabelian simple groups of order at most 10⁷, the number the
  paper gives in §7.1 (list in `results/small_groups.txt`).

## Choices where GM leave room

1. **The bound on 𝒥(M) for a single maximal subgroup.** We use GM's (e^γ + 1) · ln ln x, as GM do in
   every proof for groups of Lie type and for the sporadic groups. Robin's function
   e^γ ln ln x + 0.6483/ln ln x, which GM's constant weakens, is reported as a variant.
2. **Number of isomorphism types ℓ, classical groups of dimension ≤ 12.** ℓ ≤ C + π(f) with C from
   GM Table 3 for every group, including L₂(q). GM's own text for L₂(q) uses the weaker
   5 + log₂log₂ q. GM's sharper ℓ for single groups (L₄(4): 9, L₄(5): 11, L₅(3): 10, L₆(2): 7,
   L₇(2): 10, L₈(2): 13, S₈(2): 11) is reported only as a variant.
3. **ℓ for exceptional groups.** ⌊C + log₂log₂ q⌋, as GM Table 5 states it (not C + π(f)).
4. **Dimension ≥ 13.** In Lemma 4.3 we take k ≤ 3n/2 + 14√n + 12 + log₂log₂ q as GM state it. As a
   variant, k from GM Lemmas 4.1 and 4.2 before GM simplify it: 3n/2 + 4d(n) + π(n) + log₂log₂ q +
   3 log₂ n + 8, plus 4 for the alternating and symmetric subgroups of Lemma 4.1(2).
5. **GM Table 1 misprints.** For HN, GM give 114 000 as the smallest index, and the true index of
   A₁₂ is 1 140 000. We keep GM's value, which gives a larger bound. For the Monster, GM print
   972394611420091860000, one digit too long, and |M|/|2.B| = 97239461142009186000. We use the
   correct smaller value. Neither changes any conclusion.
6. **Sporadic groups with a table of marks** (M₂₃, M₂₄, J₃, HS, McL above 10⁷, per §7.1). We
   report the GM bound for them too, but do not count them as exceptions, since the paper uses
   their exact values.

## Results (GM's bounds, choices as above)

**Exceptions.** Exactly 18 groups of order above 10⁷ fail the condition with τ(|Out|), and they are
exactly the 18 groups of Table 3:

| S | \|Out\| | τ | ℓ | m₁ | bound on 𝒥 − 1 | product |
|---|---|---|---|---|---|---|
| L₆(2) | 2 | 2 | 23 | 63 | 3.020 | 6.04 |
| O₈⁺(2) | 6 | 4 | 22 | 120 | 1.352 | 5.41 |
| L₄(4) | 4 | 3 | 15 | 85 | 1.369 | 4.11 |
| L₃(8) | 6 | 4 | 10 | 73 | 0.957 | 3.83 |
| L₄(5) | 8 | 4 | 14 | 156 | 0.717 | 2.87 |
| L₃(9) | 4 | 3 | 10 | 91 | 0.785 | 2.36 |
| L₃(16) | 24 | 8 | 10 | 273 | 0.279 | 2.23 |
| L₇(2) | 2 | 2 | 14 | 127 | 1.020 | 2.04 |
| L₆(3) | 4 | 3 | 23 | 364 | 0.607 | 1.82 |
| L₅(3) | 2 | 2 | 12 | 121 | 0.845 | 1.69 |
| L₈(2) | 2 | 2 | 20 | 255 | 0.791 | 1.58 |
| L₃(13) | 6 | 4 | 9 | 183 | 0.363 | 1.45 |
| O₈⁺(3) | 24 | 8 | 22 | 1080 | 0.176 | 1.41 |
| S₈(2) | 1 | 1 | 18 | 120 | 1.245 | 1.25 |
| O₈⁻(2) | 2 | 2 | 10 | 119 | 0.622 | 1.24 |
| L₆(4) | 12 | 6 | 24 | 1365 | 0.181 | 1.08 |
| L₅(4) | 4 | 3 | 13 | 341 | 0.351 | 1.05 |
| L₃(11) | 2 | 2 | 9 | 133 | 0.5004 | 1.0009 |

L₃(11) fails by less than 0.1 percent. With max(2, τ) in place of τ (the scan behind Lemma 7.1) the
same 18 groups fail and no others, and S₈(2) is the only one of them with trivial Out. Among the
sporadic groups that have a table of marks, the GM bound fails for HS (product 1.43) and, with
max(2, τ), for M₂₄ (1.07).

**Closest groups that pass.** U₄(4) 0.9723, U₆(2) 0.9268, L₄(8) 0.9159, L₄(7) 0.9089, L₉(2) 0.8880.
The next are U₅(2) 0.818 and L₄(9) 0.817.

**Largest product among the groups that pass, by family.**

| family | group | product |
|---|---|---|
| alternating, n ≥ 11 | all | < 2/3 |
| sporadic and Tits, no table of marks | Co₃ (Out = 1) | 0.432 |
| sporadic, Out = C₂, no table of marks | Suz | 0.148 (bound on 𝒥 − 1: 0.0740) |
| L₂(q), q ≤ 2²⁰ | L₂(256) | 0.133 |
| classical, dimension 3–12 | U₄(4) | 0.972 |
| exceptional | G₂(4) | 0.415 |
| classical, dimension ≥ 13 | L₁₃(2) | 0.257 |

**Large q.** For classical groups of dimension 3 to 12 and exceptional groups with q > 4096 we bound
τ(|Out|) ≤ A · 2√(log₂ q) (A the largest divisor count of the part of |Out| that does not come from
field automorphisms), ℓ ≤ C + log₂log₂ q, |S| ≤ q^{n²} (or q^r from GM Table 5), and m₁ ≥ c·qᵉ
with e ≥ 2. The resulting function of q has logarithmic derivative (with respect to ln q) below
−1.77 for q ≥ 4096, so it decreases. Its value at q = 4096 is at most **2.495·10⁻⁴**, the
largest being for L₃(q). For L₂(q) with q > 2²⁰ the same kind of bound (with GM's n = 2 form) is
1.80·10⁻⁴. For dimension 13 to 60 with q > 4096, GM Lemma 4.4 gives at most 1.3·10⁻³¹. For
dimension above 60 and every q, Lemma 4.4 gives at most 9.1·10⁻⁶ (it is below 1 from dimension 41
on).

## Variants

`results/variants.csv` has, for each group of dimension ≤ 12 or exceptional group with product at
least 0.3, the product under each choice.

- Robin's function in place of (e^γ + 1) ln ln x: only 11 groups fail (L₃(8), L₃(9), L₃(16), L₄(4),
  L₄(5), L₅(3), L₆(2), L₆(3), L₇(2), L₈(2), O₈⁺(2)), and U₄(4) drops to 0.654.
- GM's sharper ℓ for single groups: L₆(2), L₄(4), L₄(5), L₇(2), L₅(3), L₈(2) still fail. S₈(2) passes
  with τ = 1 (0.761) but fails with max(2, τ) (1.52).
- σ(|S|)/|S| (exact rational) in place of F, which is valid because |M| divides |S|: only L₆(2),
  O₈⁺(2), L₄(4), L₃(8), L₄(5), L₃(9) and L₃(16) fail. L₇(2) is 0.957.
- Dimension ≥ 13 (largest three products):

| bound for 𝒥(M) | k in Lemma 4.3 | largest products |
|---|---|---|
| (e^γ+1) ln ln | GM's stated form | L₁₃(2) 0.257, O₁₄⁻(2) 0.232, O₁₄⁺(2) 0.232 |
| (e^γ+1) ln ln | Lemmas 4.1 + 4.2 | O₁₄⁻(2) 0.169, O₁₄⁺(2) 0.169, L₁₃(2) 0.162 |
| Robin | GM's stated form | L₁₃(2) 0.167, O₁₄⁻(2) 0.152, O₁₄⁺(2) 0.152 |
| Robin | Lemmas 4.1 + 4.2 | O₁₄⁻(2) 0.111, O₁₄⁺(2) 0.111, L₁₃(2) 0.105 |

## Comparison with the paper (made after the numbers above were final)

Reproduced:

- The 18 exceptions of Table 3, exactly, and the statement in the proof of Lemma 7.1 that the
  max(2, τ) scan has the same exceptions, with S₈(2) the only one with trivial Out.
- The five closest groups (U₄(4), U₆(2), L₄(7), L₄(8), L₉(2)) and their range 0.89 to 0.97 (we get
  0.888 to 0.972).
- Suzuki's group as the largest sporadic case with Out = C₂, with 0.074 as the bound on 𝒥 − 1 (the
  product with τ = 2 is 0.148).
- The sporadic groups with Out = 1 and no table of marks have 𝒥 − 1 < 0.44 (Co₃ 0.432). GM's Table 1
  data already give this, without the full ATLAS lists.
- The bound for q > 4096 is below 2.5·10⁻⁴ (2.495·10⁻⁴, for L₃).
- 97 simple groups of order at most 10⁷.

Not reproduced, or worth a look:

1. **Dimension ≥ 13, "largest product 0.17, for L₁₃(2)".** With the bound used for dimension ≤ 12
   (GM's (e^γ + 1) ln ln, which is the only choice that reproduces the 18 exceptions and the five
   values near 1), the largest product is 0.257, for L₁₃(2). The value 0.17 for L₁₃(2) comes out
   only with Robin's function (0.167). With GM's constant and the sharper k it is 0.169, but for
   O₁₄⁻(2), not L₁₃(2). Every version is far below 1, so the proof is unaffected, but the sentence
   should match one stated bound.
2. **Wording of the method.** §7.2 says GM bound 𝒥(M) by σ(|M|)/|M| "and that by Robin's
   inequality". The numbers in the paper for dimension ≤ 12 need GM's weaker form (e^γ + 1) ln ln x
   (GM Lemma 2.3). With Robin's function itself there are 11 exceptions, not 18.
3. **Table 3, S₈(2), "0.087, Garonzi–Margolis".** GM's data for S₈(2) (ℓ ≤ 11, m₁ = 120) give
   𝒥 − 1 ≤ 0.761, and Table 3's C = 18 gives 1.245. The value 0.087 cannot come from GM's bound. The
   proof of Lemma 7.1 calls it "the bound from eq-maxsum", which suggests it uses the full list of
   maximal subgroups. If so, the source column should say that. We did not recompute 0.087.
4. **U₆(2) smallest index.** The correct value is 672. If the first computation used 693 (the
   isotropic-point formula), its U₆(2) product would be 0.898 instead of 0.927. Both are inside the
   stated range, and U₈(2), U₁₀(2), U₁₂(2) change by under 1 percent of products below 0.031.
5. **L₂(q) up to 2²⁰.** The tail bound for L₂(q) is already 0.037 at q = 4096, so checking up to 2²⁰
   is needed only to bring the tail below 2.5·10⁻⁴, not for the condition itself.

## Files

- `fsg.py`: data on the families (orders, |Out|, m₁, GM's constants, sporadic data).
- `scan.py`: the scan, the tails, the variants and the sanity checks.
- `results/summary.txt`: everything printed by the run.
- `results/groups.csv`: every group with product at least 10⁻³, and all sporadic groups.
- `results/variants.csv`: the variants for groups with product at least 0.3 (σ variant as an exact
  fraction).
- `results/small_groups.txt`: the 97 groups of order at most 10⁷.
- `results/run.log`: output and timing of the last run.

## Resolution against the first computation (main session, 1 Dec 2026)

Checked after this report, in `hs/ideas/as_bounds/` (the first computation):
1. and 2. The first program uses GM's (e^γ + 1) ln ln x for the sporadic groups, the exceptional groups and
   classical dimension ≤ 12 (`pass1_b1.py`, `sporadic.py`, `tail.py`), and Robin's function for dimension
   ≥ 13 (`pass2_large_n.py`, `tail_large_n.py`). So the paper's numbers are right (0.17 for L₁₃(2) is the
   Robin value) but its method paragraph did not say which bound goes where. Paper fixed: §7.2 now states
   both bounds (GM state Robin's inequality with 0.6483 in their Section 2) and which is used where.
3. S₈(2): the 0.087 comes from `compute/simple/exc.tsv` (CTblLib maximal subgroups). Table 3's source
   column now says so.
4. U₆(2): the first program uses 672 (`families.py`, `m1_classical`), the correct value.
