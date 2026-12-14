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
