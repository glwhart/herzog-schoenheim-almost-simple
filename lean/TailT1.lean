import Mathlib

/-!
# Lemma T1 of `paper1/TAIL_LEMMAS.md`: dimension at most 12 and exceptional groups, large `q`

For a finite simple group `S` of Lie type that is classical of dimension at most 12 or exceptional,
over the field with `q` elements, the paper needs `(J(S) − 1) · max(2, τ(|Out S|)) < 1` for every
`q` beyond the range checked by computer (`q ≤ 4096`, and `q ≤ 2^20` for `L₂(q)`).

As in `TailT2.lean`, the group theory enters as hypotheses, each one an inequality between real
numbers quoted from Garonzi–Margolis (arXiv 2509.25118v2) or Kleidman–Liebeck:
* `J1 = J(S) − 1 ≤ E · (ℓ / m1) · ln(r · ln q)`, with `E = e^γ + 1` (their Corollary 2.5 and `|S| ≤ q^r`),
* `ℓ ≤ C + log₂ log₂ q` (their Tables 3 and 5), `m1 ≥ q^a` (their Tables 2 and 5),
* `tauOut = max(2, τ(|Out S|)) ≤ τs · 2√(log₂ q)`.
Every row of Table A of the note has `C ≤ 166`, `r ≤ 248`, `τs ≤ 8`, and `a ≥ 2` except `L₂` (`a = 1`).

What is proved: the product is below 1 when `a ≥ 2` and `q ≥ 4096`, and when `a ≥ 1` and `q ≥ 2^20`.
The proof puts `q` between `2^j` and `2^(j+1)`, bounds everything by a cubic polynomial in `j`, and
compares it with `4^j` or `2^j` by induction on `j`. This is cruder than the function `F(q)` of the
note (it does not give the thresholds `q₀` of Table A), but it covers exactly the range the paper needs.
-/

open Real

namespace HerzogSchoenheim.Tail1

lemma log_two_lo : (0.6931 : ℝ) < log 2 := by have := Real.log_two_gt_d9; linarith
lemma log_two_hi : log 2 < (0.69315 : ℝ) := by have := Real.log_two_lt_d9; linarith

/-- `ln x ≤ x/2048 + 6.6247`. -/
lemma log_le_2048 {x : ℝ} (hx : 0 < x) : log x ≤ x / 2048 + 6.6247 := by
  have h1 : log (x / 2048) ≤ x / 2048 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 2048) = log x - log 2048 := Real.log_div hx.ne' (by norm_num)
  have h3 : log (2048 : ℝ) = 11 * log 2 := by
    rw [show (2048 : ℝ) = 2 ^ 11 by norm_num, Real.log_pow]; norm_num
  have := log_two_hi
  linarith

/-- `√x ≤ (x + 1)/2`. -/
lemma sqrt_le_half {x : ℝ} (hx : 0 ≤ x) : √x ≤ (x + 1) / 2 := by
  rw [Real.sqrt_le_iff]
  constructor
  · linarith
  · nlinarith [sq_nonneg (x - 1)]

/-- `log₂ x ≤ x` for `x > 0`. -/
lemma logb_two_le_self {x : ℝ} (hx : 0 < x) : logb 2 x ≤ x := by
  have hl := log_two_lo
  have hh := log_two_hi
  have h2pos : 0 < log 2 := by linarith
  have h1 : log (x / 2) ≤ x / 2 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 2) = log x - log 2 := Real.log_div hx.ne' (by norm_num)
  rw [Real.logb, div_le_iff₀ h2pos]
  nlinarith

/-- The cubic polynomial in `j`. -/
noncomputable def P (j : ℝ) : ℝ := (j + 2) * (167 + j) * (0.084 * j + 6.71)

lemma P_step (j : ℝ) (hj : 12 ≤ j) : P (j + 1) ≤ 2 * P j ∧ 0 ≤ P j := by
  unfold P
  have a1 : (j + 1) + 2 ≤ 1.1 * (j + 2) := by linarith
  have b1 : 167 + (j + 1) ≤ 1.1 * (167 + j) := by linarith
  have c1 : 0.084 * (j + 1) + 6.71 ≤ 1.1 * (0.084 * j + 6.71) := by linarith
  have h := mul_le_mul (mul_le_mul a1 b1 (by linarith) (by linarith)) c1 (by linarith) (by positivity)
  have p0 : 0 ≤ (j + 2) * (167 + j) * (0.084 * j + 6.71) := by positivity
  constructor
  · nlinarith
  · exact p0

lemma poly4 (j : ℕ) (hj : 12 ≤ j) : 22.2488 * P j ≤ 0.9 * (4 : ℝ) ^ j := by
  induction j, hj using Nat.le_induction with
  | base => unfold P; norm_num
  | succ m hm ih =>
    have hmR : (12 : ℝ) ≤ m := by exact_mod_cast hm
    obtain ⟨h1, h2⟩ := P_step m hmR
    push_cast
    rw [pow_succ]
    have : (0 : ℝ) ≤ 4 ^ m := by positivity
    nlinarith

lemma poly2 (j : ℕ) (hj : 20 ≤ j) : 22.2488 * P j ≤ 0.9 * (2 : ℝ) ^ j := by
  induction j, hj using Nat.le_induction with
  | base => unfold P; norm_num
  | succ m hm ih =>
    have hmR : (12 : ℝ) ≤ m := by
      have : (20 : ℝ) ≤ m := by exact_mod_cast hm
      linarith
    obtain ⟨h1, h2⟩ := P_step m hmR
    push_cast
    rw [pow_succ]
    nlinarith

/-- **Lemma T1 beyond the computed range.** -/
theorem tail1 (q a : ℕ) (hcase : (2 ≤ a ∧ 4096 ≤ q) ∨ (1 ≤ a ∧ 2 ^ 20 ≤ q))
    (E J1 tauOut l m1 C r τs : ℝ) (hE0 : 0 ≤ E) (hE : E ≤ 2.7811)
    (hC : C ≤ 166) (hr1 : 1 ≤ r) (hr : r ≤ 248) (hτs : τs ≤ 8)
    (hJ : J1 ≤ E * (l / m1) * log (r * log q))
    (hl0 : 0 ≤ l) (hl : l ≤ C + logb 2 (logb 2 q))
    (hm1 : (q : ℝ) ^ a ≤ m1)
    (hτ0 : 0 ≤ tauOut) (hτ : tauOut ≤ τs * (2 * √(logb 2 q))) :
    J1 * tauOut < 1 := by
  have hq4096 : 4096 ≤ q := by
    rcases hcase with ⟨_, h⟩ | ⟨_, h⟩
    · exact h
    · exact le_trans (by norm_num) h
  have hq0 : q ≠ 0 := by omega
  -- q between 2^j and 2^(j+1)
  set j : ℕ := Nat.log 2 q with hjdef
  have hjlo : 2 ^ j ≤ q := Nat.pow_log_le_self 2 hq0
  have hjhi : q < 2 ^ (j + 1) := Nat.lt_pow_succ_log_self (by norm_num) q
  have hj12 : 12 ≤ j := by
    have : 2 ^ 12 < 2 ^ (j + 1) := lt_of_le_of_lt (by norm_num; exact hq4096) hjhi
    have := (Nat.pow_lt_pow_iff_right (by norm_num : 1 < 2)).mp this
    omega
  have hjR : (12 : ℝ) ≤ (j : ℝ) := by exact_mod_cast hj12
  have hQlo : (2 : ℝ) ^ j ≤ (q : ℝ) := by exact_mod_cast hjlo
  have hQhi : (q : ℝ) ≤ (2 : ℝ) ^ (j + 1) := by exact_mod_cast hjhi.le
  have hQ4096 : (4096 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq4096
  set Q : ℝ := (q : ℝ) with hQdef
  have hQpos : 0 < Q := by linarith
  have hl2 := log_two_lo
  have hl2' := log_two_hi
  have h2pos : 0 < log 2 := by linarith
  -- ln q and log₂ q
  have hLhi : log Q ≤ (j + 1) * log 2 := by
    have := Real.log_le_log hQpos hQhi
    rw [Real.log_pow] at this
    push_cast at this
    exact this
  have hLlo : 12 * log 2 ≤ log Q := by
    have := Real.log_le_log (by norm_num) hQ4096
    rw [show (4096 : ℝ) = 2 ^ 12 by norm_num, Real.log_pow] at this
    push_cast at this
    exact this
  have hL1 : 1 ≤ log Q := by linarith
  have hL0 : 0 < log Q := by linarith
  set u : ℝ := logb 2 Q with hu
  have hu0 : 0 < u := by rw [hu, Real.logb]; exact div_pos hL0 h2pos
  have huj : u ≤ j + 1 := by rw [hu, Real.logb, div_le_iff₀ h2pos]; exact hLhi
  -- the three factors
  have hl' : l ≤ 167 + j := by
    have := logb_two_le_self hu0
    linarith
  have hlg : log (r * log Q) ≤ 0.084 * j + 6.71 := by
    have h1 := log_le_2048 (show 0 < r * log Q by positivity)
    have h2 : r * log Q ≤ 248 * ((j + 1) * 0.69315) := by
      have hL' : log Q ≤ (j + 1) * 0.69315 := by nlinarith
      exact mul_le_mul hr hL' hL0.le (by norm_num)
    linarith
  have hlg0 : 0 ≤ log (r * log Q) := Real.log_nonneg (by nlinarith)
  have hτ' : tauOut ≤ 8 * (j + 2) := by
    have h1 := sqrt_le_half hu0.le
    have h2 : τs * (2 * √u) ≤ 8 * (2 * √u) :=
      mul_le_mul_of_nonneg_right hτs (by positivity)
    linarith
  -- the denominator
  have hQ1 : (1 : ℝ) ≤ Q := by linarith
  have key : ∃ D : ℝ, 0 < D ∧ D ≤ m1 ∧ 22.2488 * P j ≤ 0.9 * D := by
    rcases hcase with ⟨ha, _⟩ | ⟨ha, hq20⟩
    · refine ⟨(4 : ℝ) ^ j, by positivity, ?_, poly4 j hj12⟩
      have h1 : Q ^ 2 ≤ Q ^ a := pow_le_pow_right₀ hQ1 ha
      have h2 : ((2 : ℝ) ^ j) ^ 2 ≤ Q ^ 2 := pow_le_pow_left₀ (by positivity) hQlo 2
      have h3 : ((2 : ℝ) ^ j) ^ 2 = (4 : ℝ) ^ j := by
        rw [← pow_mul, mul_comm, pow_mul]; norm_num
      linarith
    · have hj20 : 20 ≤ j := by
        have : 2 ^ 20 < 2 ^ (j + 1) := lt_of_le_of_lt hq20 hjhi
        have := (Nat.pow_lt_pow_iff_right (by norm_num : 1 < 2)).mp this
        omega
      refine ⟨(2 : ℝ) ^ j, by positivity, ?_, poly2 j hj20⟩
      have h1 : Q ^ 1 ≤ Q ^ a := pow_le_pow_right₀ hQ1 ha
      rw [pow_one] at h1
      linarith
  obtain ⟨D, hD0, hDm, hPD⟩ := key
  have hm1pos : 0 < m1 := lt_of_lt_of_le hD0 hDm
  have hj0 : (0 : ℝ) ≤ j := by linarith
  -- assemble
  have hJ' : J1 ≤ E * ((167 + j) / D) * (0.084 * j + 6.71) := by
    have h1 : l / m1 ≤ (167 + j) / D := by
      calc l / m1 ≤ (167 + j) / m1 := by gcongr
        _ ≤ (167 + j) / D := by gcongr
    have h0 : 0 ≤ l / m1 := div_nonneg hl0 hm1pos.le
    calc J1 ≤ E * (l / m1) * log (r * log Q) := hJ
      _ ≤ E * ((167 + j) / D) * (0.084 * j + 6.71) := by gcongr
  have hb0 : 0 ≤ E * ((167 + j) / D) * (0.084 * j + 6.71) := by positivity
  have e : E * ((167 + j) / D) * (0.084 * j + 6.71) * (8 * (j + 2)) = (8 * E) * P j / D := by
    unfold P; field_simp
  have hP0 : 0 ≤ P j := (P_step j hjR).2
  calc J1 * tauOut
      ≤ E * ((167 + j) / D) * (0.084 * j + 6.71) * (8 * (j + 2)) := mul_le_mul hJ' hτ' hτ0 hb0
    _ = (8 * E) * P j / D := e
    _ ≤ 0.9 := by
        rw [div_le_iff₀ hD0]
        have : (8 * E) * P j ≤ 22.2488 * P j := mul_le_mul_of_nonneg_right (by linarith) hP0
        linarith
    _ < 1 := by norm_num

end HerzogSchoenheim.Tail1

#print axioms HerzogSchoenheim.Tail1.tail1
