module

public import Solution

@[expose] public section

open scoped Pointwise

/-- Our own statement, written by us and not by the author. Let G be a finite solvable group and let
g_0 H_0, ..., g_{k-1} H_{k-1} (k ≥ 2) be left cosets of subgroups such that every element of G lies in
exactly one of them. Then two of the subgroups, H_i and H_j with i ≠ j, have the same index. -/
theorem our_HS_finite_solvable {G : Type*} [Group G] [Finite G] [Group.IsSolvable G]
    (k : ℕ) (hk : 2 ≤ k) (H : Fin k → Subgroup G) (g : Fin k → G)
    (hpart : ∀ x : G, ∃! i : Fin k, x ∈ g i • (H i : Set G)) :
    ∃ i j : Fin k, i ≠ j ∧ (H i).index = (H j).index := by
  classical
  have hnt : Nontrivial G := by
    by_contra hcon
    rw [not_nontrivial_iff_subsingleton] at hcon
    have hmem : ∀ i : Fin k, (1 : G) ∈ g i • (H i : Set G) := fun i => by
      have h : g i • (1 : G) ∈ g i • (H i : Set G) :=
        Set.smul_mem_smul_set (SetLike.mem_coe.mpr (H i).one_mem)
      rwa [Subsingleton.elim (g i • (1 : G)) 1] at h
    have h01 := (hpart 1).unique (hmem ⟨0, by omega⟩) (hmem ⟨1, by omega⟩)
    simp [Fin.ext_iff] at h01
  have hG : 1 < ENat.card G := (ENat.one_lt_card_iff_nontrivial G).mpr hnt
  have hι : 1 < Fintype.card (Fin k) := by simp only [Fintype.card_fin]; omega
  let P : Erdos274.Group.ExactCovering G (Fin k) :=
    { parts := H
      reps := g
      nonempty := fun i => ⟨1, SetLike.mem_coe.mpr (H i).one_mem⟩
      disjoint := by
        intro i _ j _ hij
        change Disjoint (g i • (H i : Set G)) (g j • (H j : Set G))
        exact Set.disjoint_left.mpr fun x hx hx' => hij ((hpart x).unique hx hx')
      covers := by
        refine Set.eq_univ_of_forall fun x => ?_
        obtain ⟨i, hi, -⟩ := hpart x
        exact Set.mem_iUnion.mpr ⟨i, hi⟩ }
  obtain ⟨i, j, hij, h⟩ := Erdos274.Palomar.herzog_schonheim_solvable hG hι P
  exact ⟨i, j, hij, h⟩

#print axioms our_HS_finite_solvable
#print axioms Erdos274.Palomar.herzog_schonheim_solvable
#print axioms Erdos274.Palomar.erdos_274_solvable
