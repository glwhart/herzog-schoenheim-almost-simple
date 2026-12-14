# The test-value formula, checked against Theorem 3.1

Both programs of Computation 2 compute the test value κ(G/S) · (𝒥(S) − 1) by the same formula, so a
mistake in that formula would pass both of them unnoticed. This folder checks the formula against the
statement of Theorem 3.1, and checks the numbers that Computation 2 reports.

## The code, read against the theorem

**Program 1** (`compute/simple/main.g`, with `ind.g`).
- `IndByMaxes(X)` returns {1} together with [X : M] · Ind(M) for a representative M of each conjugacy
  class of maximal subgroups of X. This is Ind(X). Every proper subgroup H lies in a maximal subgroup M,
  and [X : H] = [X : M][M : H]. Conjugate subgroups have the same index, so representatives suffice.
  Memoizing on `IdGroup` is safe, because isomorphic groups have the same set of indices.
- `J := JofInd(I)` is the sum of 1/m over Ind(S), including m = 1, so `J - 1` is 𝒥(S) − 1.
- The groups G: `Q` is Aut(S)/Inn(S) ≅ Out(S). For each conjugacy class of subgroups R of Q, G is the
  preimage of R, so G/S ≅ R. This gives each almost simple group with socle S once, as Computation 2
  says.
- `crude := Length(IR) * (J - 1)` with `IR := IndByMaxes(R)` is κ(G/S) · (𝒥(S) − 1), the test value of
  Theorem 3.1 with N = S.

**Program 2** (`compute/check2/simple/`).
- `JMinusOne(n, orders)` in `lib.g` sums 1/m over the indices m = n/d > 1, which is 𝒥(S) − 1.
- `task2.g` finds Ind(B) from the conjugacy classes of subgroups of B ≅ G/S, and `compare.py` forms
  `len(IndQ) * J_minus_1`, the same test value.

The other value that both programs compute (`sharp` in program 1, `T` in program 2: the sum over ℓ of
#{h : hℓ ∈ Ind(G)}/ℓ) belongs to an earlier, sharper criterion. The paper does not use it.

The values used with Theorem 4.1 are computed by no program in Computations 1 and 2. They are rechecked
separately in `compute/theorem41/values.py`.

## The numbers

`check_test_values.py` (standard library only) rebuilds every test value from the two ingredients each
program wrote out, κ(G/S) and 𝒥(S) − 1, and checks that

1. program 1's printed test value is κ(G/S) · (𝒥(S) − 1) for all 251 groups;
2. the two programs give the same multiset of 251 exact test values;
3. in each program the test value is at least 1 for exactly the six groups of Computation 2
   (S₅ 43/30, PGL(2, 7) 22/21, S₆, PGL(2, 9) and M₁₀ 11/10, Aut(A₆) 33/20), and the largest value
   below 1 is 23/30, for S₇.

Run it from the top of the repository:

    python3 compute/formula_check/check_test_values.py

All checks pass.
