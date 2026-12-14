# Computations behind "The Herzog–Schönheim conjecture for almost simple groups"

C. B. Owens and G. L. W. Hart. This file maps every computer-assisted statement in the paper to the program
that produced it, the file that holds the result, and the second program that confirms it. Paths are
relative to the top of this repository. Each second program was written without opening the first one,
and its results were compared with the first only after they were final.

## Software

| software | version | used for |
|---|---|---|
| GAP | 4.16.1 (through GAP.jl 0.17.11, Julia 1.11.7) | Computations 1, 2, 4 |
| TomLib | 1.2.11 | Computations 1, 4 (tables of marks) |
| CTblLib | 1.3.11 | Computations 1, 4 (maximal subgroups, checks of orders) |
| ClassicalMaximals | 1.1 (U₃(8) built by hand; fixed in 1.2) | Computations 1, 4 |
| AtlasRep | 2.1.12 | Computation 1 (second program) |
| Magma | V2.29-10 (online calculator) | check of the ClassicalMaximals lists in Computation 4 |
| Python | 3, standard library (sympy and mpmath for `compute/check2/families`) | Computation 3, Lemmas 7.2–7.5, Section 7.7, the Theorem 4.1 values |
| Lean | v4.37.0-rc1 with mathlib rev 31ce06ea | Theorem 3.1 and the inequalities of Lemmas 7.3 and 7.4 |

The exact Julia environment is pinned in `compute/env/Project.toml` and `Manifest.toml`. The full list,
with the other GAP packages, is in `compute/VERSIONS.md`. The GAP jobs ran on a Slurm cluster, and the
`.sbatch` files show the resources used.

## Map

| statement in the paper | first program | result file | second program and its result |
|---|---|---|---|
| **Computation 1**: Ind(S) for the 97 simple groups of order ≤ 10⁷ and M₂₃, M₂₄, J₃, HS, McL | `compute/simple/main.g`, `main2.g`, `ind.g`, `patch.g` (recursion over GAP's maximal subgroups); `spor.g` (tables of marks for ten sporadic groups); driver `run.jl`, jobs `all.sbatch`, `rest.sbatch`, `spor.sbatch`; merged by `merge.py` | `compute/simple/table.csv`, `table_sporadic.csv`, `table.md` | `compute/check2/simple/task1.g`, `lib.g` (recursion from GAP's routines for alternating groups, ClassicalMaximals, AtlasRep; no tables of marks); `check2_task1.csv`. `compare.py`: 127 values, all agree. |
| **Computation 2**: the test value κ(G/S)·(𝒥(S) − 1) of the 251 almost simple groups with socle of order ≤ 10⁷ | same programs as Computation 1 (column `crude` of `table.csv`) | `compute/simple/table.csv`, `table.md` | `compute/check2/simple/task2.g`; `check2_task2.csv`. `compare.py` compares, socle by socle, the number of groups, the numbers κ(G/S) and the test values: 1015 comparisons, all agree. The formula itself, read against Theorem 3.1, and the six values at least 1: `compute/formula_check/` (`check_test_values.py`). |
| **Computation 3**: the scan of all groups of Lie type with \|S\| > 10⁷, n ≤ 12 or exceptional, q ≤ 4096 (q ≤ 2²⁰ for L₂); the 18 exceptions of Table 2 | `ideas/as_bounds/pass1_b1.py` with `families.py`, `common.py` | printed by the script | `compute/check2/families/scan.py` (written from the paper of Garonzi and Margolis); `results/summary.txt`, `groups.csv`: the same 18 exceptions and no others. |
| **Computation 4**: the bounds of Table 2 for the 18 exceptions | `compute/simple/exc.g`, `exc2.g` (output `exc.tsv`, `exc2.tsv`); sharper bounds `compute/tight/tight.g`, `tight_cm.g`, `ct.g`, driver `run.jl` | `compute/tight/results.md` (exact fractions), raw output in `compute/tight/raw/` | `compute/check2/table3/` (`bound.g`, `run_exact.g`, `run_bound.g`); `table3_check.csv`: every bound at or below the paper's. |
| Computation 4: ClassicalMaximals lists of the nine groups that use it | (as above) | | `compute/check2/magma/README.md`: Magma gives the same classes and orders for all nine. |
| Comparison of the quoted data (R6), (R7), (R10) with GAP | `compute/crosscheck/cm.g`, `native.g`, `exc.g` | `compute/crosscheck/RESULTS.md`, `compare_output.txt` | |
| **Lemma 7.2** and Table 1 (sporadic groups) | `ideas/as_bounds/sporadic.py` | printed by the script | `compute/check2/families/scan.py` (Co₃, 0.432, the largest) |
| **Lemma 7.3** and the last column of Table 5 | `ideas/as_bounds/tail_lemmas.py` (part T1), `tail.py` | printed by the script | `lean/TailT1.lean` (the inequalities, from the quoted constants) |
| **Lemma 7.4** | `ideas/as_bounds/tail_lemmas.py` (part T2), `pass2_large_n.py`, `tail_large_n.py` | printed by the scripts | `lean/TailT2.lean` |
| **Lemma 7.5** and Table 3 (14 groups, q = 2, 13 ≤ n ≤ 16) | `ideas/as_bounds/tail_lemmas.py` (function `rankin`) | printed by the script | `compute/check2/families/scan.py` covers these groups with a cruder bound (largest 0.257, for L₁₃(2)) |
| **Section 7.7**, Lemma 7.8, Proposition 7.9, Table 4 (L₂(q) without a computer) | `ideas/14_checks/maxsub.py`, `run_maxsub.py` | printed by the scripts | `ideas/14_checks/independent_check.py` (standard library only): every row of Table 4, the value 0.804 at q = 128, the largest value 0.87 (at q = 23) among the 29 prime powers 23 ≤ q < 128 other than 25 and 27, monotonicity on a grid up to 10¹⁵, and A(q) at least the exact value for every q ≤ 271 |
| **Theorem 3.1** | | | `lean/TheoremA.lean`: a complete Lean 4 proof (`theoremA`), no `sorry` |
| The values used with **Theorem 4.1**: Λ(C₂₄) and Λ(C₂ × C₂) in Section 4, the six groups of Lemma 4.2, the four cases in the proof of Theorem 6.2 | worked by hand in the paper | | `compute/theorem41/values.py` (standard library only): recomputes all 16 values in exact arithmetic from the sets Ind(S) of `check2_task1.csv`, and checks that those sets are the ones printed in Lemma 4.2. All agree. |

The README and results files inside the folders were written when the computations were run, for an
earlier draft of the paper, and some of them use its numbering. Table 2 of this paper is "Table 3" there,
Lemmas 7.2–7.5 are "Lemmas 5.2–5.5" or "Lemmas T1, T2", and Section 7.7 is "§5.7". The map above uses
the numbering of the paper.

## Rerunning

- **Python scripts** run on any machine: `python3 ideas/as_bounds/pass1_b1.py`,
  `python3 compute/theorem41/values.py`, `python3 compute/formula_check/check_test_values.py`, and, from inside `ideas/14_checks`, `python3 run_maxsub.py`
  and `python3 independent_check.py`. `python3 compute/check2/families/scan.py` takes about 3.5 CPU
  minutes and needs sympy and mpmath.
- **GAP programs** need the environment in `compute/env` (`julia --project=compute/env -e 'using Pkg;
  Pkg.instantiate()'`, then `source compute/env.sh`, after adjusting its paths). Each folder's README or
  results file gives the commands and the jobs that were run. The slowest groups are U₄(3), G₂(3),
  L₂(251), L₄(3) and L₅(2).
- **Lean files**: see `lean/README.md`.

## Known limits

- The second programs take their subgroup data from GAP, as the first ones do, so a bug in GAP itself
  would not be caught. Section 7.7 and the comparison with CTblLib's orders of maximal subgroups are the
  checks that do not go through the same GAP routines.
- Both programs compute the test value κ(G/S) · (𝒥(S) − 1) by the same formula. `compute/formula_check/`
  reads that formula in each program against Theorem 3.1.
- Seven rows of Table 2 rest on ClassicalMaximals and its Magma original, which could share an error.
  The margins in those rows are large (the largest μ(S) times the bound is 0.29).
- The values of |Out(S)| were checked against Steinberg (1960), 3.4–3.6, and Kleidman–Liebeck Table
  5.1.A. The values of m₁ agree with Kleidman–Liebeck Table 5.2.A except for U_n(2) with n ≥ 8 even and
  6 ∤ n, and PΩ₂ₘ⁺(3), where `ideas/as_bounds/families.py` uses the smaller values of Mazurov (1993) and
  Vasil'ev–Mazurov (1994), which (R10) cites. These agree with GAP (`compute/crosscheck/out`) up to
  dimension 12, and with Guest, Morris, Praeger and Spiga (Trans. AMS 367 (2015), Table 4).
