import Mathlib

/-!
# Theorem A for the Herzog–Schönheim conjecture

A *coset partition* of a group `G` cuts `G` into `k ≥ 2` left cosets `a i * H i`, with every element
of `G` in exactly one of them. The Herzog–Schönheim conjecture says two of the subgroups `H i` must
have the same index. `HS G` below says that `G` satisfies the conjecture.

**Theorem A.** Let `N` be a normal subgroup of a finite group `G`. Suppose `G ⧸ N` satisfies the
conjecture and `|Ind(G ⧸ N)| · (J(N) − 1) < 1`, where `Ind(X)` is the set of subgroup indices of `X`
and `J(X)` is the sum of `1/m` over `m ∈ Ind(X)`. Then `G` satisfies the conjecture.

The proof follows `hs/EXPOSITION.md` §2.
* If every `H i` contains `N`, the partition passes down to `G ⧸ N` with the same indices.
* Otherwise some piece `a i₀ * H i₀` does not contain `N`, and we look inside the coset `a i₀ * N`.
  The pieces that meet it cut it into cosets of `H i ⊓ N`, so their local indices
  `ℓ i = [N : H i ⊓ N]` satisfy `Σ 1/ℓ i = 1`, and none of them is 1.
  Since `[G : H i] = [G : H i ⊔ N] · ℓ i` and the indices `[G : H i]` are all different, a given
  value of `ℓ` occurs at most `|Ind(G ⧸ N)|` times. So `1 ≤ |Ind(G ⧸ N)| · (J(N) − 1)`.
-/

open Classical

namespace HerzogSchoenheim

/-- `G` satisfies the Herzog–Schönheim conjecture: whenever `G` is cut into `k ≥ 2` left cosets
`a i * H i`, with every element in exactly one of them, two of the subgroups have the same index. -/
def HS (G : Type*) [Group G] : Prop :=
  ∀ (k : ℕ) (a : Fin k → G) (H : Fin k → Subgroup G), 2 ≤ k →
    (∀ g : G, ∃! i, (a i)⁻¹ * g ∈ H i) →
    ∃ i j, i ≠ j ∧ (H i).index = (H j).index

/-- The set of subgroup indices of a finite group. -/
noncomputable def Ind (G : Type*) [Group G] : Finset ℕ :=
  (Nat.card G).divisors.filter (fun m => ∃ K : Subgroup G, K.index = m)

/-- Garonzi and Margolis's quantity: the sum of `1/m` over the distinct subgroup indices `m`. -/
noncomputable def J (G : Type*) [Group G] : ℚ := ∑ m ∈ Ind G, (1 : ℚ) / m

variable {G : Type*} [Group G] [Finite G]

lemma mem_Ind {X : Type*} [Group X] [Finite X] {m : ℕ} :
    m ∈ Ind X ↔ ∃ K : Subgroup X, K.index = m := by
  unfold Ind
  rw [Finset.mem_filter, Nat.mem_divisors]
  constructor
  · exact fun h => h.2
  · rintro ⟨K, rfl⟩
    exact ⟨⟨K.index_dvd_card, Nat.card_pos.ne'⟩, K, rfl⟩

lemma one_mem_Ind {X : Type*} [Group X] [Finite X] : 1 ∈ Ind X :=
  mem_Ind.2 ⟨⊤, Subgroup.index_top⟩

/-- For `N` normal, `[H ⊔ N : H] = [N : H ⊓ N]`. -/
lemma relIndex_sup_eq (H N : Subgroup G) [N.Normal] :
    H.relIndex (H ⊔ N) = H.relIndex N := by
  have h1 := Subgroup.relIndex_mul_card H (H ⊔ N)
  have h2 := Subgroup.relIndex_mul_card N (H ⊔ N)
  have h3 := Subgroup.relIndex_mul_card N H
  have h4 := Subgroup.relIndex_mul_card H N
  rw [inf_of_le_left (le_sup_left : H ≤ H ⊔ N)] at h1
  rw [inf_of_le_left (le_sup_right : N ≤ H ⊔ N), Subgroup.relIndex_sup_right] at h2
  rw [inf_comm N H] at h3
  have hpos : 0 < N.relIndex H * Nat.card (H ⊓ N : Subgroup G) := by
    rw [h3]; exact Nat.card_pos
  apply Nat.eq_of_mul_eq_mul_right hpos
  calc H.relIndex (H ⊔ N) * (N.relIndex H * Nat.card (H ⊓ N : Subgroup G))
      = H.relIndex (H ⊔ N) * Nat.card H := by rw [h3]
    _ = Nat.card (H ⊔ N : Subgroup G) := h1
    _ = N.relIndex H * Nat.card N := h2.symm
    _ = N.relIndex H * (H.relIndex N * Nat.card (H ⊓ N : Subgroup G)) := by rw [h4]
    _ = H.relIndex N * (N.relIndex H * Nat.card (H ⊓ N : Subgroup G)) := by ring

/-- The index splits as `[G : H] = [G : H ⊔ N] · [N : H ⊓ N]` (quotient index times local index). -/
lemma index_eq_mul (H N : Subgroup G) [N.Normal] :
    H.index = (H ⊔ N).index * H.relIndex N := by
  rw [← relIndex_sup_eq H N, ← Subgroup.relIndex_mul_index (le_sup_left : H ≤ H ⊔ N), mul_comm]

omit [Finite G] in
/-- For `N ≤ K`, an element lies in `K` exactly when its image lies in the image of `K`. -/
lemma mk_mem_map_iff (N K : Subgroup G) [N.Normal] (hK : N ≤ K) (x : G) :
    ((x : G ⧸ N) ∈ K.map (QuotientGroup.mk' N)) ↔ x ∈ K := by
  show QuotientGroup.mk' N x ∈ K.map (QuotientGroup.mk' N) ↔ x ∈ K
  rw [← Subgroup.mem_comap, Subgroup.comap_map_eq, QuotientGroup.ker_mk', sup_of_le_left hK]

theorem theoremA (N : Subgroup G) [N.Normal] (hQ : HS (G ⧸ N))
    (hJ : ((Ind (G ⧸ N)).card : ℚ) * (J N - 1) < 1) : HS G := by
  intro k a H hk hpart
  by_contra hne
  push Not at hne
  have hd : ∀ i j, (H i).index = (H j).index → i = j := fun i j h => by
    by_contra hij
    exact hne i j hij h
  by_cases hsat : ∀ i, N ≤ H i
  · -- Every piece is a union of cosets of `N`: pass to the quotient.
    have hmem : ∀ i (g : G), ((a i : G ⧸ N))⁻¹ * (g : G ⧸ N) ∈ (H i).map (QuotientGroup.mk' N)
        ↔ (a i)⁻¹ * g ∈ H i := by
      intro i g
      rw [← QuotientGroup.mk_inv, ← QuotientGroup.mk_mul]
      exact mk_mem_map_iff N (H i) (hsat i) _
    obtain ⟨i, j, hij, hidx⟩ := hQ k (fun i => (a i : G ⧸ N))
      (fun i => (H i).map (QuotientGroup.mk' N)) hk (by
        intro q
        obtain ⟨g, rfl⟩ := QuotientGroup.mk_surjective q
        obtain ⟨i, hi, hu⟩ := hpart g
        exact ⟨i, (hmem i g).2 hi, fun j hj => hu j ((hmem j g).1 hj)⟩)
    apply hij
    apply hd
    have hi := Subgroup.index_map_eq (H i) (QuotientGroup.mk'_surjective N)
      (by rw [QuotientGroup.ker_mk']; exact hsat i)
    have hj := Subgroup.index_map_eq (H j) (QuotientGroup.mk'_surjective N)
      (by rw [QuotientGroup.ker_mk']; exact hsat j)
    rw [← hi, ← hj]
    exact hidx
  · -- Some piece does not contain `N`: count inside the coset `a i₀ * N`.
    push Not at hsat
    obtain ⟨i₀, hi₀⟩ := hsat
    have : Fintype N := Fintype.ofFinite N
    -- `C i`: the elements `n` of `N` with `a i₀ * n` in piece `i`.
    let C : Fin k → Finset N :=
      fun i => Finset.univ.filter (fun n : N => (a i)⁻¹ * (a i₀ * n) ∈ H i)
    let S : Finset (Fin k) := Finset.univ.filter (fun i => (C i).Nonempty)
    -- (1) The pieces cut `a i₀ * N` into disjoint parts.
    have hone : ∀ n : N, (∑ i, if (a i)⁻¹ * (a i₀ * n) ∈ H i then 1 else 0) = 1 := by
      intro n
      obtain ⟨i, hi, hu⟩ := hpart (a i₀ * n)
      rw [Finset.sum_eq_single i]
      · simp [hi]
      · intro j _ hj
        rw [ite_eq_right_iff]
        intro hjm
        exact absurd (hu j hjm) hj
      · intro h
        exact absurd (Finset.mem_univ i) h
    have hsum : ∑ i, (C i).card = Fintype.card N := by
      simp only [C, Finset.card_filter]
      rw [Finset.sum_comm]
      simp only [hone, Finset.sum_const, Finset.card_univ, smul_eq_mul, mul_one]
    -- (2) A piece that meets `a i₀ * N` meets it in a coset of `H i ⊓ N`.
    have hcard : ∀ i, (C i).Nonempty → (C i).card * (H i).relIndex N = Fintype.card N := by
      intro i ⟨n₀, hn₀⟩
      have hn₀' : (a i)⁻¹ * (a i₀ * n₀) ∈ H i := (Finset.mem_filter.1 hn₀).2
      have hCi : C i = (Finset.univ.filter (fun m : N => m ∈ (H i).subgroupOf N)).image
          (fun m => n₀ * m) := by
        ext n
        simp only [C, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_image]
        constructor
        · intro hn
          refine ⟨n₀⁻¹ * n, ?_, mul_inv_cancel_left n₀ n⟩
          rw [Subgroup.mem_subgroupOf]
          have : ((n₀⁻¹ * n : N) : G) = ((a i)⁻¹ * (a i₀ * n₀))⁻¹ * ((a i)⁻¹ * (a i₀ * n)) := by
            push_cast; group
          rw [this]
          exact (H i).mul_mem ((H i).inv_mem hn₀') hn
        · rintro ⟨m, hm, rfl⟩
          rw [Subgroup.mem_subgroupOf] at hm
          have : (a i)⁻¹ * (a i₀ * ((n₀ * m : N) : G)) = ((a i)⁻¹ * (a i₀ * n₀)) * (m : G) := by
            push_cast; group
          rw [this]
          exact (H i).mul_mem hn₀' hm
      rw [hCi, Finset.card_image_of_injective _ (mul_right_injective n₀)]
      have hK : (Finset.univ.filter (fun m : N => m ∈ (H i).subgroupOf N)).card
          = Nat.card ((H i).subgroupOf N) := by
        rw [← Nat.card_eq_finsetCard]
        exact Nat.card_congr (Equiv.subtypeEquivRight (fun m => by simp))
      rw [hK, ← Nat.card_eq_fintype_card]
      exact ((H i).subgroupOf N).card_mul_index
    -- (3) No piece that meets `a i₀ * N` contains all of it, so every local index is at least 2.
    have hℓ1 : ∀ i, (C i).Nonempty → (H i).relIndex N ≠ 1 := by
      intro i ⟨n₀, hn₀⟩ h1
      have hNi : N ≤ H i := Subgroup.relIndex_eq_one.1 h1
      have hn₀' : (a i)⁻¹ * (a i₀ * n₀) ∈ H i := (Finset.mem_filter.1 hn₀).2
      have hxi : (a i)⁻¹ * a i₀ ∈ H i := by
        have : (a i)⁻¹ * a i₀ = ((a i)⁻¹ * (a i₀ * n₀)) * (n₀ : G)⁻¹ := by group
        rw [this]
        exact (H i).mul_mem hn₀' ((H i).inv_mem (hNi n₀.2))
      have hx0 : (a i₀)⁻¹ * a i₀ ∈ H i₀ := by
        rw [inv_mul_cancel]; exact (H i₀).one_mem
      obtain ⟨j, _, hu⟩ := hpart (a i₀)
      have hii : i = i₀ := (hu i hxi).trans (hu i₀ hx0).symm
      rw [hii] at hNi
      exact hi₀ hNi
    -- (4) The local indices satisfy `Σ 1/ℓ i = 1`.
    have hNpos : (Fintype.card N : ℚ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
    have hSsum : ∑ i ∈ S, ((C i).card : ℚ) = Fintype.card N := by
      rw [Finset.sum_filter]
      have : ∀ i, (if (C i).Nonempty then ((C i).card : ℚ) else 0) = (C i).card := by
        intro i
        split_ifs with h
        · rfl
        · simp [Finset.not_nonempty_iff_eq_empty.1 h]
      simp only [this]
      exact_mod_cast hsum
    have hfrac : ∑ i ∈ S, (1 : ℚ) / (H i).relIndex N = 1 := by
      have hterm : ∀ i ∈ S, (1 : ℚ) / (H i).relIndex N = (C i).card / Fintype.card N := by
        intro i hi
        have h := hcard i (Finset.mem_filter.1 hi).2
        have hℓ : ((H i).relIndex N : ℚ) ≠ 0 := by
          have : (C i).card * (H i).relIndex N ≠ 0 := by rw [h]; exact Fintype.card_ne_zero
          exact_mod_cast right_ne_zero_of_mul this
        rw [div_eq_div_iff hℓ hNpos, one_mul]
        exact_mod_cast h.symm
      rw [Finset.sum_congr rfl hterm, ← Finset.sum_div, hSsum, div_self hNpos]
    -- (5) Each value of the local index occurs at most `|Ind(G ⧸ N)|` times.
    have hmaps : ∀ i ∈ S, (H i).relIndex N ∈ (Ind N).erase 1 := by
      intro i hi
      rw [Finset.mem_erase]
      exact ⟨hℓ1 i (Finset.mem_filter.1 hi).2, mem_Ind.2 ⟨(H i).subgroupOf N, rfl⟩⟩
    have hfib : ∀ m ∈ (Ind N).erase 1,
        (S.filter (fun i => (H i).relIndex N = m)).card ≤ (Ind (G ⧸ N)).card := by
      intro m _
      apply Finset.card_le_card_of_injOn (fun i => (H i ⊔ N).index)
      · intro i _
        exact mem_Ind.2 ⟨(H i ⊔ N).map (QuotientGroup.mk' N),
          Subgroup.index_map_eq _ (QuotientGroup.mk'_surjective N)
            (by rw [QuotientGroup.ker_mk']; exact le_sup_right)⟩
      · intro i hi j hj hij
        have hi' := (Finset.mem_filter.1 hi).2
        have hj' := (Finset.mem_filter.1 hj).2
        apply hd
        rw [index_eq_mul (H i) N, index_eq_mul (H j) N, hi', hj']
        exact congrArg (· * m) hij
    -- (6) Put the pieces together.
    have hJ1 : J N - 1 = ∑ m ∈ (Ind N).erase 1, (1 : ℚ) / m := by
      unfold J
      rw [← Finset.add_sum_erase _ _ one_mem_Ind]
      simp
    have hbound : ∑ i ∈ S, (1 : ℚ) / (H i).relIndex N ≤ (Ind (G ⧸ N)).card * (J N - 1) := by
      rw [← Finset.sum_fiberwise_of_maps_to hmaps, hJ1, Finset.mul_sum]
      apply Finset.sum_le_sum
      intro m hm
      rw [Finset.sum_congr rfl (g := fun _ => (1 : ℚ) / m)
        (fun i hi => by rw [(Finset.mem_filter.1 hi).2])]
      rw [Finset.sum_const, nsmul_eq_mul]
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      exact_mod_cast hfib m hm
    linarith

end HerzogSchoenheim

#print axioms HerzogSchoenheim.theoremA
