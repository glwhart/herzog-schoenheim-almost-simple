# The Herzog–Schönheim conjecture for almost simple groups: code and data

Code, data and Lean proofs for the paper *The Herzog–Schönheim conjecture for almost simple groups* by
C. Braxton Owens and Gus L. W. Hart (Brigham Young University),
[arXiv:2612.23369](https://arxiv.org/abs/2612.23369).

**Start with [`COMPUTATIONS.md`](COMPUTATIONS.md).** It maps each computer-assisted statement of the paper
(Computations 1–4, Lemmas 7.2–7.5, Section 7.7, the values used with Theorem 4.1) to the program that
produced it, its output, and the second, independently written program that confirms it.

| folder | contents |
|---|---|
| `compute/simple` | Computations 1 and 2: Ind(S) and the test values, in GAP |
| `compute/tight`, `compute/simple/exc*.g` | Computation 4: the bounds for the 18 groups of Table 2 |
| `compute/check2` | the second programs (simple groups, the family scan, Table 2, the Magma check) |
| `compute/crosscheck` | comparison of the quoted data (R6), (R7), (R10) with GAP |
| `compute/theorem41` | the values used with Theorem 4.1, in exact arithmetic |
| `compute/formula_check` | the test-value formula of both programs, read against Theorem 3.1 |
| `compute/env`, `compute/env.sh`, `compute/VERSIONS.md` | the pinned Julia/GAP environment |
| `ideas/as_bounds` | Computation 3 and Lemmas 7.2–7.5 (Python) |
| `ideas/14_checks` | Section 7.7, the groups L₂(q) (Python) |
| `lean` | Lean 4 proofs of Theorem 3.1 and of the inequalities in Lemmas 7.3 and 7.4. `lean/README.md` compares their statements with the paper, and `lean/checks` holds the build and kernel check |
| `lean/menon_check` | our build and kernel check of Menon's Lean proof for solvable groups, which the paper uses for one family |
