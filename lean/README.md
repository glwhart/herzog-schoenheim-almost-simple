# Lean proofs

Toolchain: Lean v4.37.0-rc1 with mathlib rev 31ce06ea. Each file compiles with no `sorry` and no
warnings, and `#print axioms` lists only the three standard axioms (propext, Classical.choice,
Quot.sound).

| file | what it proves |
|---|---|
| `TheoremA.lean` | Theorem 3.1 of the paper (`theoremA`): if N is normal in a finite group G, G/N satisfies the conjecture and \|Ind(G/N)\| · (𝒥(N) − 1) < 1, then G satisfies the conjecture. `HS G`, `Ind G` and `J G` are defined in the file. |
| `TailT1.lean` | Lemma 7.3 beyond the range of Computation 3 (`tail1`): T(S) = (𝒥(S) − 1) · max(2, τ(\|Out S\|)) < 1 for q ≥ 4096 when a ≥ 2, and for q ≥ 2²⁰ when a ≥ 1, for the constants of every row of Table 5 (c ≤ 166, r ≤ 248, τ* ≤ 8) |
| `TailT2.lean` | Lemma 7.4 (`tail_core`, `tail_nonunitary`, `tail_unitary`): T(S) < 1 for the classical groups of dimension n ≥ 13 with q ≥ 3 or n ≥ 17. The 14 groups with q = 2 and n ≤ 16 are Lemma 7.5, checked in Python. |

In `TailT1.lean` and `TailT2.lean` the group theory enters as hypotheses: each quoted fact about finite
simple groups (the bounds of Garonzi and Margolis, the orders and the smallest indices from Kleidman and
Liebeck) is an inequality between real numbers, and the file proves that these inequalities imply the
bound of the lemma. The quoted facts themselves are not formalized, since mathlib does not have the
finite simple groups of Lie type.

To check a file, make a mathlib project with this toolchain and run it there:

    lake +leanprover-community/mathlib4:lean-toolchain new hs-lean math
    cd hs-lean && lake exe cache get
    lake env lean /path/to/lean/TheoremA.lean

## Statement check against the paper (14 Dec 2026)

Each Lean statement was read against the paper as submitted, to catch a hypothesis or constant that
compiles but says something other than the paper.

* `theoremA` is Theorem 3.1. `HS`, `Ind` and `J` match the paper's conjecture (k ≥ 2 left cosets, every
  element in exactly one), Ind(Q) and 𝒥(N); `(Ind (G ⧸ N)).card` is κ(G/N). G is finite, as in the paper.
* `tail1` is the conclusion T(S) < 1 of Lemma 7.3 beyond Computation 3. Its hypotheses are what the proof
  of Lemma 7.3 takes from Lemma 7.1(b), (R7) and (R10): 𝒥(S) − 1 ≤ E(ν/m₁) ln(r ln q) (from |S|/m₁ ≤ q^r),
  ν ≤ c + log₂log₂q, m₁ ≥ q^a, max(2, τ(|Out S|)) ≤ τ*·2√(log₂q), E ≤ 2.7811. In the 45 rows of Table 5,
  c ≤ 166, r ≤ 248, τ* ≤ 8, τ* = τ*(b) in every row, and a ≥ 2 in every row but L₂ (a = 1). The ranges
  q ≥ 4096 (a ≥ 2) and q ≥ 2²⁰ (a = 1) meet those of Computation 3.
* `tail_nonunitary` and `tail_unitary` are the conclusion T(S) < 1 of Lemma 7.4 for q ≥ 3, or n ≥ 17.
  Their hypotheses are the proof's: (R2) with the first sum bounded by k·E ln(n² ln q)/m₁ and the second by
  h·E ln(3δn ln q)·q^(3δn)/|S|; k and h exactly as in (R4) and (R5); m₁ ≥ q^(n−2) and the two lower bounds
  for |S| from (R6); max(2, τ(|Out S|)) ≤ 2√(2n log₂q) from (R10). The corrected m₁ of (R10) for U_n(2) and
  PΩ⁺_2m(3) still satisfies m₁ ≥ q^(n−2).

No mismatch found. The Lean files do not contain the quoted results (R1)–(R10), Lemma 7.1, or the step
from them to the hypotheses above. Those are checked by hand in the paper.

## Build and kernel check (14 Dec 2026)

The three files were built and checked on the BYU cluster with Lean 4.37.0-rc1 and mathlib v4.37.0-rc1
(job 16383280). The scripts, lakefile, manifest and logs are in `checks/`. In the scripts the user name in
the scratch paths is replaced by `$USER` (`%u` in the `#SBATCH` line).

* `lake build` finished with exit 0. There is no `sorry` and no error. The lakefile turns on mathlib's
  style linters, and their warnings are all about style: lines over 100 characters, `open Classical`,
  `show` where `change` is preferred, a numeric projection, and the note that mathlib now prefers the
  `module` header. None affects what is proved.
* `#print axioms` for `theoremA`, `tail1`, `tail_core`, `tail_nonunitary` and `tail_unitary` lists only
  propext, Classical.choice and Quot.sound, Lean's three standard axioms.
* `leanchecker --fresh` on each module replays every declaration, all of mathlib included, through Lean's
  kernel without trusting any compiled file. It finished with exit 0 for all three modules (45 to 47 min
  each). The exit codes in the log come from `PIPESTATUS[0]`, not from the `tail` after the pipe.

## Menon's proof for solvable groups

For one family of groups the paper uses Menon's theorem that every finite solvable group satisfies the
conjecture, a preprint with a Lean proof. Our build and kernel check of that proof, and our own statement
of the theorem proved from it, are in `menon_check/`.
