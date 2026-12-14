import Mathlib

/-!
# Lemma T2 of `paper1/TAIL_LEMMAS.md`: classical groups of dimension at least 13

For a finite simple classical group `S` of dimension `n ≥ 13` over the field with `q` elements, the
paper needs `(J(S) − 1) · max(2, τ(|Out S|)) < 1`, except for 14 groups with `q = 2` and `n ≤ 16`.

Lean's library has no finite simple groups of Lie type, so the group theory enters as hypotheses.
Each hypothesis is one inequality between real numbers, quoted from Garonzi–Margolis
(arXiv 2509.25118v2) or Kleidman–Liebeck. What is proved here is the analysis: that these
inequalities force the product below 1 for every `n ≥ 13` and `q ≥ 2` with `q ≥ 3` or `n ≥ 17`.

The real numbers stand for
* `J1 = J(S) − 1`, `tauOut = max(2, τ(|Out S|))`, `E = e^γ + 1`,
* `k`  the number of isomorphism types of maximal subgroups of order at least `X = q^(3δn)`,
* `h`  the number of classes of maximal subgroups,
* `m1` the smallest index of a proper subgroup, `oS = |S|`.

The proof does not use monotonicity in real variables. It bounds every logarithm and square root by
a linear function, which leaves a polynomial in `n` and `q` against a power of `q`, and that is
settled by induction on `n`.
-/

open Real

namespace HerzogSchoenheim.Tail

/-! ## Elementary bounds on logarithms and square roots -/

lemma log_two_lo : (0.6931 : ℝ) < log 2 := by have := Real.log_two_gt_d9; linarith
lemma log_two_hi : log 2 < (0.69315 : ℝ) := by have := Real.log_two_lt_d9; linarith

/-- `ln x ≤ x/16 + 1.7726`. -/
lemma log_le_sixteenth {x : ℝ} (hx : 0 < x) : log x ≤ x / 16 + 1.7726 := by
  have h1 : log (x / 16) ≤ x / 16 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 16) = log x - log 16 := Real.log_div hx.ne' (by norm_num)
  have h3 : log (16 : ℝ) = 4 * log 2 := by
    rw [show (16 : ℝ) = 2 ^ 4 by norm_num, Real.log_pow]; norm_num
  have := log_two_hi
  linarith

/-- `ln x ≤ x/2 − 0.3068`. -/
lemma log_le_half {x : ℝ} (hx : 0 < x) : log x ≤ x / 2 - 0.3068 := by
  have h1 : log (x / 2) ≤ x / 2 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 2) = log x - log 2 := Real.log_div hx.ne' (by norm_num)
  have := log_two_hi
  linarith

/-- `log₂ x ≤ 0.7214 x − 0.4428` for `x ≥ 2`. -/
lemma logb_two_le {x : ℝ} (hx : 2 ≤ x) : logb 2 x ≤ 0.7214 * x - 0.4428 := by
  have hl := log_two_lo
  have h2pos : 0 < log 2 := by linarith
  have h1 : log (x / 2) ≤ x / 2 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 2) = log x - log 2 := Real.log_div (by linarith) (by norm_num)
  have h3 : 0 ≤ (x / 2 - 1) * (1.4428 * log 2 - 1) :=
    mul_nonneg (by linarith) (by nlinarith)
  rw [Real.logb, div_le_iff₀ h2pos]
  nlinarith

/-- `log₂ x ≤ x` for `x > 0`. -/
lemma logb_two_le_self {x : ℝ} (hx : 0 < x) : logb 2 x ≤ x := by
  have hl := log_two_lo
  have hh := log_two_hi
  have h2pos : 0 < log 2 := by linarith
  have h1 : log (x / 2) ≤ x / 2 - 1 := Real.log_le_sub_one_of_pos (by positivity)
  have h2 : log (x / 2) = log x - log 2 := Real.log_div hx.ne' (by norm_num)
  rw [Real.logb, div_le_iff₀ h2pos]
  nlinarith

/-- `√x ≤ 0.078125 x + 3.2`. -/
lemma sqrt_le_lin {x : ℝ} (hx : 0 ≤ x) : √x ≤ 0.078125 * x + 3.2 := by
  rw [Real.sqrt_le_iff]
  constructor
  · linarith
  · nlinarith [sq_nonneg (0.078125 * x - 3.2)]

/-- `√x ≤ x/8 + 2`. -/
lemma sqrt_le_lin8 {x : ℝ} (hx : 0 ≤ x) : √x ≤ x / 8 + 2 := by
  rw [Real.sqrt_le_iff]
  constructor
  · linarith
  · nlinarith [sq_nonneg (x / 8 - 2)]

/-! ## The two polynomials -/

/-- Linear upper bound for `log₂ q`. -/
noncomputable def ut (Q : ℝ) : ℝ := 0.7214 * Q - 0.4428
/-- Linear upper bound for `ln q`. -/
noncomputable def Lt (Q : ℝ) : ℝ := Q / 2 - 0.3068

noncomputable def f1 (N Q : ℝ) : ℝ := 3.25 * N + 40 + ut Q
noncomputable def f2 (N Q : ℝ) : ℝ := N / 8 + 2.5452 + Lt Q
noncomputable def f3 (N Q : ℝ) : ℝ := 0.15625 * (N * ut Q) + 3.2
noncomputable def g1 (N Q : ℝ) : ℝ := 2 * N ^ 6 + N * ut Q
noncomputable def g2 (N Q : ℝ) : ℝ := N / 16 + 0.7726 + 6 * Lt Q

lemma cube_bound {a b c A B C Q : ℝ} (_ha : 0 ≤ a) (hb : 0 ≤ b) (hQ : 0 ≤ Q)
    (hA : 0 ≤ A) (hB : 0 ≤ B)
    (h1 : a ≤ A * Q) (h2 : b ≤ B * Q) (h3 : c ≤ C * Q) (hc : 0 ≤ c) :
    a * b * c ≤ A * B * C * Q ^ 3 := by
  have hab : a * b ≤ (A * Q) * (B * Q) := mul_le_mul h1 h2 hb (by positivity)
  have : a * b * c ≤ (A * Q) * (B * Q) * (C * Q) :=
    mul_le_mul hab h3 hc (by positivity)
  calc a * b * c ≤ (A * Q) * (B * Q) * (C * Q) := this
    _ = A * B * C * Q ^ 3 := by ring

/-- First polynomial against `q^(n-2)`. -/
lemma polyA (Q : ℝ) (n : ℕ) (h : (2 ≤ Q ∧ 17 ≤ n) ∨ (3 ≤ Q ∧ 13 ≤ n)) :
    5.5622 * (f1 n Q * f2 n Q * f3 n Q) ≤ 0.9 * Q ^ (n - 2) := by
  have step : ∀ m : ℕ, 13 ≤ m → 2 ≤ Q →
      5.5622 * (f1 m Q * f2 m Q * f3 m Q) ≤ 0.9 * Q ^ (m - 2) →
      5.5622 * (f1 (m + 1 : ℕ) Q * f2 (m + 1 : ℕ) Q * f3 (m + 1 : ℕ) Q) ≤ 0.9 * Q ^ (m + 1 - 2) := by
    intro m hm hQ ih
    have hmR : (13 : ℝ) ≤ m := by exact_mod_cast hm
    have e : m + 1 - 2 = (m - 2) + 1 := by omega
    rw [e, pow_succ]
    push_cast
    simp only [f1, f2, f3, ut, Lt] at ih ⊢
    have a0 : 0 ≤ 3.25 * (m : ℝ) + 40 + (0.7214 * Q - 0.4428) := by nlinarith
    have b0 : 0 ≤ (m : ℝ) / 8 + 2.5452 + (Q / 2 - 0.3068) := by nlinarith
    have c0 : 0 ≤ 0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2 := by
      have : 0 ≤ (m : ℝ) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) (by linarith)
      linarith
    have a1 : 3.25 * ((m : ℝ) + 1) + 40 + (0.7214 * Q - 0.4428)
        ≤ 1.25 * (3.25 * (m : ℝ) + 40 + (0.7214 * Q - 0.4428)) := by nlinarith
    have b1 : ((m : ℝ) + 1) / 8 + 2.5452 + (Q / 2 - 0.3068)
        ≤ 1.25 * ((m : ℝ) / 8 + 2.5452 + (Q / 2 - 0.3068)) := by nlinarith
    have c1 : 0.15625 * (((m : ℝ) + 1) * (0.7214 * Q - 0.4428)) + 3.2
        ≤ 1.25 * (0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2) := by
      have : 0 ≤ ((m : ℝ) - 4) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) (by linarith)
      nlinarith
    have hprod := mul_le_mul (mul_le_mul a1 b1 (by nlinarith) (by nlinarith)) c1
      (by
        have : 0 ≤ ((m : ℝ) + 1) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) (by linarith)
        linarith) (by positivity)
    have hQpow : 0 ≤ Q ^ (m - 2) := by positivity
    have habc : 0 ≤ (3.25 * (m : ℝ) + 40 + (0.7214 * Q - 0.4428))
        * ((m : ℝ) / 8 + 2.5452 + (Q / 2 - 0.3068))
        * (0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2) := by positivity
    nlinarith [mul_nonneg hQpow (by linarith : (0 : ℝ) ≤ Q - 2)]
  rcases h with ⟨hQ, hn⟩ | ⟨hQ, hn⟩
  · induction n, hn using Nat.le_induction with
    | base =>
      have hQ0 : (0 : ℝ) ≤ Q := by linarith
      have hc := cube_bound (a := f1 (17 : ℕ) Q) (b := f2 (17 : ℕ) Q) (c := f3 (17 : ℕ) Q)
        (A := 48.125) (B := 2.6817) (C := 2.9282) (Q := Q)
        (by simp only [f1, ut]; push_cast; nlinarith) (by simp only [f2, Lt]; push_cast; nlinarith) hQ0
        (by norm_num) (by norm_num)
        (by simp only [f1, ut]; push_cast; nlinarith) (by simp only [f2, Lt]; push_cast; nlinarith)
        (by simp only [f3, ut]; push_cast; nlinarith) (by simp only [f3, ut]; push_cast; nlinarith)
      have hp : (2 : ℝ) ^ 12 ≤ Q ^ 12 := pow_le_pow_left₀ (by norm_num) hQ 12
      have hQ3 : 0 ≤ Q ^ 3 := by positivity
      have e : Q ^ (17 - 2) = Q ^ 12 * Q ^ 3 := by rw [← pow_add]
      rw [e]
      nlinarith [mul_le_mul_of_nonneg_right hp hQ3]
    | succ m hm ih => exact step m (by omega) hQ ih
  · induction n, hn using Nat.le_induction with
    | base =>
      have hQ0 : (0 : ℝ) ≤ Q := by linarith
      have hc := cube_bound (a := f1 (13 : ℕ) Q) (b := f2 (13 : ℕ) Q) (c := f3 (13 : ℕ) Q)
        (A := 27.991) (B := 1.7878) (C := 2.2323) (Q := Q)
        (by simp only [f1, ut]; push_cast; nlinarith) (by simp only [f2, Lt]; push_cast; nlinarith) hQ0
        (by norm_num) (by norm_num)
        (by simp only [f1, ut]; push_cast; nlinarith) (by simp only [f2, Lt]; push_cast; nlinarith)
        (by simp only [f3, ut]; push_cast; nlinarith) (by simp only [f3, ut]; push_cast; nlinarith)
      have hp : (3 : ℝ) ^ 8 ≤ Q ^ 8 := pow_le_pow_left₀ (by norm_num) hQ 8
      have hQ3 : 0 ≤ Q ^ 3 := by positivity
      have e : Q ^ (13 - 2) = Q ^ 8 * Q ^ 3 := by rw [← pow_add]
      rw [e]
      nlinarith [mul_le_mul_of_nonneg_right hp hQ3]
    | succ m hm ih => exact step m hm (by linarith) ih

/-- Second polynomial against `q^(2n+6)`. -/
lemma polyB (Q : ℝ) (n : ℕ) (h : (2 ≤ Q ∧ 17 ≤ n) ∨ (3 ≤ Q ∧ 13 ≤ n)) :
    22.2488 * (g1 n Q * g2 n Q * f3 n Q) ≤ 0.05 * Q ^ (2 * n + 6) := by
  have step : ∀ m : ℕ, 13 ≤ m → 2 ≤ Q →
      22.2488 * (g1 m Q * g2 m Q * f3 m Q) ≤ 0.05 * Q ^ (2 * m + 6) →
      22.2488 * (g1 (m + 1 : ℕ) Q * g2 (m + 1 : ℕ) Q * f3 (m + 1 : ℕ) Q)
        ≤ 0.05 * Q ^ (2 * (m + 1) + 6) := by
    intro m hm hQ ih
    have hmR : (13 : ℝ) ≤ m := by exact_mod_cast hm
    have e : 2 * (m + 1) + 6 = (2 * m + 6) + 2 := by ring
    rw [e, pow_add]
    push_cast
    simp only [g1, g2, f3, ut, Lt] at ih ⊢
    have u0 : 0 ≤ 0.7214 * Q - 0.4428 := by linarith
    have m6 : ((m : ℝ) + 1) ^ 6 ≤ 1.6 * (m : ℝ) ^ 6 := by
      have h1 : (m : ℝ) + 1 ≤ (14 / 13) * m := by linarith
      have h2 : ((m : ℝ) + 1) ^ 6 ≤ ((14 / 13) * m) ^ 6 := pow_le_pow_left₀ (by positivity) h1 6
      have h3 : ((14 / 13 : ℝ) * m) ^ 6 = (14 / 13) ^ 6 * (m : ℝ) ^ 6 := by ring
      have h4 : ((14 : ℝ) / 13) ^ 6 ≤ 1.6 := by norm_num
      have h5 : 0 ≤ (m : ℝ) ^ 6 := by positivity
      nlinarith
    have hmu : 0 ≤ (m : ℝ) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) u0
    have a0 : 0 ≤ 2 * (m : ℝ) ^ 6 + (m : ℝ) * (0.7214 * Q - 0.4428) := by positivity
    have b0 : 0 ≤ (m : ℝ) / 16 + 0.7726 + 6 * (Q / 2 - 0.3068) := by nlinarith
    have c0 : 0 ≤ 0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2 := by linarith
    have a1 : 2 * ((m : ℝ) + 1) ^ 6 + ((m : ℝ) + 1) * (0.7214 * Q - 0.4428)
        ≤ 1.6 * (2 * (m : ℝ) ^ 6 + (m : ℝ) * (0.7214 * Q - 0.4428)) := by
      have : 0 ≤ (0.6 * (m : ℝ) - 1) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) u0
      nlinarith
    have b1 : ((m : ℝ) + 1) / 16 + 0.7726 + 6 * (Q / 2 - 0.3068)
        ≤ 1.25 * ((m : ℝ) / 16 + 0.7726 + 6 * (Q / 2 - 0.3068)) := by nlinarith
    have c1 : 0.15625 * (((m : ℝ) + 1) * (0.7214 * Q - 0.4428)) + 3.2
        ≤ 1.25 * (0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2) := by
      have : 0 ≤ ((m : ℝ) - 4) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) u0
      nlinarith
    have hprod := mul_le_mul (mul_le_mul a1 b1 (by nlinarith) (by positivity)) c1
      (by
        have : 0 ≤ ((m : ℝ) + 1) * (0.7214 * Q - 0.4428) := mul_nonneg (by linarith) u0
        linarith) (by positivity)
    have hQpow : 0 ≤ Q ^ (2 * m + 6) := by positivity
    have hQ2 : (4 : ℝ) ≤ Q ^ 2 := by nlinarith
    have habc : 0 ≤ (2 * (m : ℝ) ^ 6 + (m : ℝ) * (0.7214 * Q - 0.4428))
        * ((m : ℝ) / 16 + 0.7726 + 6 * (Q / 2 - 0.3068))
        * (0.15625 * ((m : ℝ) * (0.7214 * Q - 0.4428)) + 3.2) := by positivity
    nlinarith [mul_nonneg hQpow (by linarith : (0 : ℝ) ≤ Q ^ 2 - 4)]
  rcases h with ⟨hQ, hn⟩ | ⟨hQ, hn⟩
  · induction n, hn using Nat.le_induction with
    | base =>
      have hQ0 : (0 : ℝ) ≤ Q := by linarith
      have hc := cube_bound (a := g1 (17 : ℕ) Q) (b := g2 (17 : ℕ) Q) (c := f3 (17 : ℕ) Q)
        (A := 24137582) (B := 3) (C := 2.9282) (Q := Q)
        (by simp only [g1, ut]; push_cast; nlinarith) (by simp only [g2, Lt]; push_cast; nlinarith) hQ0
        (by norm_num) (by norm_num)
        (by simp only [g1, ut]; push_cast; nlinarith) (by simp only [g2, Lt]; push_cast; nlinarith)
        (by simp only [f3, ut]; push_cast; nlinarith) (by simp only [f3, ut]; push_cast; nlinarith)
      have hp : (2 : ℝ) ^ 37 ≤ Q ^ 37 := pow_le_pow_left₀ (by norm_num) hQ 37
      have hQ3 : 0 ≤ Q ^ 3 := by positivity
      have e : Q ^ (2 * 17 + 6) = Q ^ 37 * Q ^ 3 := by rw [← pow_add]
      rw [e]
      nlinarith [mul_le_mul_of_nonneg_right hp hQ3]
    | succ m hm ih => exact step m (by omega) hQ ih
  · induction n, hn using Nat.le_induction with
    | base =>
      have hQ0 : (0 : ℝ) ≤ Q := by linarith
      have hc := cube_bound (a := g1 (13 : ℕ) Q) (b := g2 (13 : ℕ) Q) (c := f3 (13 : ℕ) Q)
        (A := 3217883) (B := 3) (C := 2.2323) (Q := Q)
        (by simp only [g1, ut]; push_cast; nlinarith) (by simp only [g2, Lt]; push_cast; nlinarith) hQ0
        (by norm_num) (by norm_num)
        (by simp only [g1, ut]; push_cast; nlinarith) (by simp only [g2, Lt]; push_cast; nlinarith)
        (by simp only [f3, ut]; push_cast; nlinarith) (by simp only [f3, ut]; push_cast; nlinarith)
      have hp : (3 : ℝ) ^ 29 ≤ Q ^ 29 := pow_le_pow_left₀ (by norm_num) hQ 29
      have hQ3 : 0 ≤ Q ^ 3 := by positivity
      have e : Q ^ (2 * 13 + 6) = Q ^ 29 * Q ^ 3 := by rw [← pow_add]
      rw [e]
      nlinarith [mul_le_mul_of_nonneg_right hp hQ3]
    | succ m hm ih => exact step m hm (by linarith) ih

/-! ## The main statement -/

/-- **Lemma T2, core form.** `r` stands for `X / |S|`. -/
theorem tail_core (n q : ℕ) (hn : 13 ≤ n) (hq : 2 ≤ q) (hcase : 3 ≤ q ∨ 17 ≤ n)
    (E J1 tauOut k h m1 r : ℝ) (hE0 : 0 ≤ E) (hE : E ≤ 2.7811)
    (hJ : J1 ≤ k * (E * log ((n : ℝ) ^ 2 * log q)) / m1 + h * (E * log (6 * n * log q)) * r)
    (hk0 : 0 ≤ k) (hk : k ≤ 1.5 * n + 14 * √n + 12 + logb 2 (logb 2 q))
    (hh0 : 0 ≤ h) (hh : h ≤ 2 * (n : ℝ) ^ (5.2 : ℝ) + n * logb 2 (logb 2 q))
    (hm1 : (q : ℝ) ^ (n - 2) ≤ m1) (hr0 : 0 ≤ r) (hr : r ≤ 4 / (q : ℝ) ^ (2 * n + 6))
    (hτ0 : 0 ≤ tauOut) (hτ : tauOut ≤ 2 * √(2 * n * logb 2 q)) :
    J1 * tauOut < 1 := by
  have hN : (13 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hQ : (2 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq
  have hcase' : (2 ≤ (q : ℝ) ∧ 17 ≤ n) ∨ (3 ≤ (q : ℝ) ∧ 13 ≤ n) := by
    rcases hcase with h3 | h17
    · right; exact ⟨by exact_mod_cast h3, hn⟩
    · left; exact ⟨hQ, h17⟩
  have hpA := polyA (q : ℝ) n hcase'
  have hpB := polyB (q : ℝ) n hcase'
  set N : ℝ := (n : ℝ) with hNdef
  set Q : ℝ := (q : ℝ) with hQdef
  have hl2 := log_two_lo
  have hL0 : 0 < log Q := Real.log_pos (by linarith)
  have hLlo : (0.6931 : ℝ) ≤ log Q := by
    have : log 2 ≤ log Q := Real.log_le_log (by norm_num) hQ
    linarith
  have hLt : log Q ≤ Lt Q := by unfold Lt; exact log_le_half (by linarith)
  set u : ℝ := logb 2 Q with hu
  have hu0 : 0 < u := by rw [hu, Real.logb]; exact div_pos hL0 (by linarith)
  have hut : u ≤ ut Q := by unfold ut; exact logb_two_le hQ
  have hlu : logb 2 u ≤ ut Q := (logb_two_le_self hu0).trans hut
  have hN0 : (0 : ℝ) ≤ N := by linarith
  -- the number of large maximal subgroups
  have hk' : k ≤ f1 N Q := by
    have := sqrt_le_lin8 hN0
    unfold f1; linarith
  have hf1_0 : 0 ≤ f1 N Q := le_trans hk0 hk'
  -- the two logarithms
  have hlogN : log N ≤ N / 16 + 1.7726 := log_le_sixteenth (by linarith)
  have hN2 : (1 : ℝ) ≤ N ^ 2 := by nlinarith
  have hlg1 : log (N ^ 2 * log Q) ≤ f2 N Q := by
    have e : log (N ^ 2 * log Q) = 2 * log N + log (log Q) := by
      rw [Real.log_mul (by positivity) hL0.ne', Real.log_pow]; norm_num
    have : log (log Q) ≤ log Q - 1 := Real.log_le_sub_one_of_pos hL0
    unfold f2; linarith
  have hlg1_0 : 0 ≤ log (N ^ 2 * log Q) := by
    apply Real.log_nonneg
    have : (169 : ℝ) ≤ N ^ 2 := by nlinarith
    nlinarith
  have hf2_0 : 0 ≤ f2 N Q := le_trans hlg1_0 hlg1
  have hlg2 : log (6 * N * log Q) ≤ g2 N Q := by
    have e : log (6 * N * log Q) = log N + log (6 * log Q) := by
      rw [show 6 * N * log Q = N * (6 * log Q) by ring,
        Real.log_mul (by linarith) (by positivity)]
    have : log (6 * log Q) ≤ 6 * log Q - 1 := Real.log_le_sub_one_of_pos (by positivity)
    unfold g2; linarith
  have hlg2_0 : 0 ≤ log (6 * N * log Q) := by
    apply Real.log_nonneg
    nlinarith
  have hg2_0 : 0 ≤ g2 N Q := le_trans hlg2_0 hlg2
  -- the number of classes of maximal subgroups
  have hh' : h ≤ g1 N Q := by
    have hp : N ^ (5.2 : ℝ) ≤ N ^ 6 := by
      have := Real.rpow_le_rpow_of_exponent_le (show (1 : ℝ) ≤ N by linarith)
        (show (5.2 : ℝ) ≤ ((6 : ℕ) : ℝ) by norm_num)
      rwa [Real.rpow_natCast] at this
    have : N * logb 2 u ≤ N * ut Q := mul_le_mul_of_nonneg_left hlu hN0
    unfold g1; linarith
  have hg1_0 : 0 ≤ g1 N Q := le_trans hh0 hh'
  -- the square root from the number of divisors
  have hs : √(2 * N * u) ≤ f3 N Q := by
    have h0 : 0 ≤ 2 * N * u := by positivity
    have h1 := sqrt_le_lin h0
    have h2 : N * u ≤ N * ut Q := mul_le_mul_of_nonneg_left hut hN0
    unfold f3; linarith
  have hf3_0 : 0 ≤ f3 N Q := le_trans (Real.sqrt_nonneg _) hs
  have hτ' : tauOut ≤ 2 * f3 N Q := by linarith
  have hQpos : 0 < Q := by linarith
  have hQa : 0 < Q ^ (n - 2) := by positivity
  have hQb : 0 < Q ^ (2 * n + 6) := by positivity
  have hm1pos : 0 < m1 := lt_of_lt_of_le hQa hm1
  -- first sum
  have hA : k * (E * log (N ^ 2 * log Q)) / m1 ≤ f1 N Q * (E * f2 N Q) / Q ^ (n - 2) := by
    have num : k * (E * log (N ^ 2 * log Q)) ≤ f1 N Q * (E * f2 N Q) :=
      mul_le_mul hk' (mul_le_mul_of_nonneg_left hlg1 hE0) (mul_nonneg hE0 hlg1_0) hf1_0
    have num0 : 0 ≤ f1 N Q * (E * f2 N Q) := mul_nonneg hf1_0 (mul_nonneg hE0 hf2_0)
    calc k * (E * log (N ^ 2 * log Q)) / m1
        ≤ f1 N Q * (E * f2 N Q) / m1 := by gcongr
      _ ≤ f1 N Q * (E * f2 N Q) / Q ^ (n - 2) := by gcongr
  -- second sum
  have hB : h * (E * log (6 * N * log Q)) * r
      ≤ g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) :=
    mul_le_mul
      (mul_le_mul hh' (mul_le_mul_of_nonneg_left hlg2 hE0) (mul_nonneg hE0 hlg2_0) hg1_0)
      hr hr0 (mul_nonneg hg1_0 (mul_nonneg hE0 hg2_0))
  have hJ' : J1 ≤ f1 N Q * (E * f2 N Q) / Q ^ (n - 2)
      + g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) := by linarith
  have PA0 : 0 ≤ f1 N Q * f2 N Q * f3 N Q := by positivity
  have PB0 : 0 ≤ g1 N Q * g2 N Q * f3 N Q := by positivity
  have t1 : f1 N Q * (E * f2 N Q) / Q ^ (n - 2) * (2 * f3 N Q) ≤ 0.9 := by
    rw [div_mul_eq_mul_div, div_le_iff₀ hQa]
    have : f1 N Q * (E * f2 N Q) * (2 * f3 N Q) = (2 * E) * (f1 N Q * f2 N Q * f3 N Q) := by ring
    rw [this]
    have : (2 * E) * (f1 N Q * f2 N Q * f3 N Q) ≤ 5.5622 * (f1 N Q * f2 N Q * f3 N Q) :=
      mul_le_mul_of_nonneg_right (by linarith) PA0
    linarith
  have t2 : g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) * (2 * f3 N Q) ≤ 0.05 := by
    have e : g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) * (2 * f3 N Q)
        = (8 * E) * (g1 N Q * g2 N Q * f3 N Q) / Q ^ (2 * n + 6) := by
      field_simp; ring
    rw [e, div_le_iff₀ hQb]
    have : (8 * E) * (g1 N Q * g2 N Q * f3 N Q) ≤ 22.2488 * (g1 N Q * g2 N Q * f3 N Q) :=
      mul_le_mul_of_nonneg_right (by linarith) PB0
    linarith
  have hsum0 : 0 ≤ f1 N Q * (E * f2 N Q) / Q ^ (n - 2)
      + g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) := by positivity
  calc J1 * tauOut
      ≤ (f1 N Q * (E * f2 N Q) / Q ^ (n - 2)
          + g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6))) * (2 * f3 N Q) :=
        mul_le_mul hJ' hτ' hτ0 hsum0
    _ = f1 N Q * (E * f2 N Q) / Q ^ (n - 2) * (2 * f3 N Q)
          + g1 N Q * (E * g2 N Q) * (4 / Q ^ (2 * n + 6)) * (2 * f3 N Q) := by ring
    _ ≤ 0.9 + 0.05 := add_le_add t1 t2
    _ < 1 := by norm_num

/-- **Lemma T2 for linear, symplectic and orthogonal groups.** Here `X = q^(3n)` and
`|S| ≥ q^(n(n-2)/2) / 4`, written as `q^(n(n-2)) ≤ (4|S|)^2`. -/
theorem tail_nonunitary (n q : ℕ) (hn : 13 ≤ n) (hq : 2 ≤ q) (hcase : 3 ≤ q ∨ 17 ≤ n)
    (E J1 tauOut k h m1 oS : ℝ) (hE0 : 0 ≤ E) (hE : E ≤ 2.7811)
    (hJ : J1 ≤ k * (E * log ((n : ℝ) ^ 2 * log q)) / m1
      + h * (E * log (3 * n * log q)) * ((q : ℝ) ^ (3 * n) / oS))
    (hk0 : 0 ≤ k) (hk : k ≤ 1.5 * n + 14 * √n + 12 + logb 2 (logb 2 q))
    (hh0 : 0 ≤ h) (hh : h ≤ 2 * (n : ℝ) ^ (5.2 : ℝ) + n * logb 2 (logb 2 q))
    (hm1 : (q : ℝ) ^ (n - 2) ≤ m1)
    (hS0 : 0 < oS) (hS : (q : ℝ) ^ (n * (n - 2)) ≤ (4 * oS) ^ 2)
    (hτ0 : 0 ≤ tauOut) (hτ : tauOut ≤ 2 * √(2 * n * logb 2 q)) :
    J1 * tauOut < 1 := by
  have hN : (13 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hQ : (2 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq
  have hL0 : 0 < log (q : ℝ) := Real.log_pos (by linarith)
  have hQ1 : (1 : ℝ) ≤ (q : ℝ) := by linarith
  have hexp : 2 * (5 * n + 6) ≤ n * (n - 2) := by
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
    have : 13 + m - 2 = m + 11 := by omega
    rw [this]; nlinarith
  have h1 : ((q : ℝ) ^ (5 * n + 6)) ^ 2 ≤ (4 * oS) ^ 2 := by
    rw [← pow_mul, mul_comm]
    exact le_trans (pow_le_pow_right₀ hQ1 hexp) hS
  have h2 : (q : ℝ) ^ (5 * n + 6) ≤ 4 * oS :=
    le_of_pow_le_pow_left₀ two_ne_zero (by positivity) h1
  have hr : (q : ℝ) ^ (3 * n) / oS ≤ 4 / (q : ℝ) ^ (2 * n + 6) := by
    rw [div_le_div_iff₀ hS0 (by positivity), ← pow_add]
    have : 3 * n + (2 * n + 6) = 5 * n + 6 := by ring
    rw [this]; linarith
  have hlog : log (3 * n * log (q : ℝ)) ≤ log (6 * n * log (q : ℝ)) :=
    Real.log_le_log (by positivity) (by nlinarith)
  have hr0 : 0 ≤ (q : ℝ) ^ (3 * n) / oS := by positivity
  refine tail_core n q hn hq hcase E J1 tauOut k h m1 _ hE0 hE ?_ hk0 hk hh0 hh hm1 hr0 hr hτ0 hτ
  have : h * (E * log (3 * n * log (q : ℝ))) * ((q : ℝ) ^ (3 * n) / oS)
      ≤ h * (E * log (6 * n * log (q : ℝ))) * ((q : ℝ) ^ (3 * n) / oS) := by gcongr
  linarith

/-- **Lemma T2 for unitary groups.** Here `X = q^(6n)` and `|S| ≥ q^(n(n-1)) / 3`. -/
theorem tail_unitary (n q : ℕ) (hn : 13 ≤ n) (hq : 2 ≤ q) (hcase : 3 ≤ q ∨ 17 ≤ n)
    (E J1 tauOut k h m1 oS : ℝ) (hE0 : 0 ≤ E) (hE : E ≤ 2.7811)
    (hJ : J1 ≤ k * (E * log ((n : ℝ) ^ 2 * log q)) / m1
      + h * (E * log (6 * n * log q)) * ((q : ℝ) ^ (6 * n) / oS))
    (hk0 : 0 ≤ k) (hk : k ≤ 1.5 * n + 14 * √n + 12 + logb 2 (logb 2 q))
    (hh0 : 0 ≤ h) (hh : h ≤ 2 * (n : ℝ) ^ (5.2 : ℝ) + n * logb 2 (logb 2 q))
    (hm1 : (q : ℝ) ^ (n - 2) ≤ m1)
    (hS0 : 0 < oS) (hS : (q : ℝ) ^ (n * (n - 1)) ≤ 3 * oS)
    (hτ0 : 0 ≤ tauOut) (hτ : tauOut ≤ 2 * √(2 * n * logb 2 q)) :
    J1 * tauOut < 1 := by
  have hQ : (2 : ℝ) ≤ (q : ℝ) := by exact_mod_cast hq
  have hQ1 : (1 : ℝ) ≤ (q : ℝ) := by linarith
  have hexp : 8 * n + 6 ≤ n * (n - 1) := by
    obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
    have : 13 + m - 1 = m + 12 := by omega
    rw [this]; nlinarith
  have h2 : (q : ℝ) ^ (8 * n + 6) ≤ 4 * oS := by
    have := le_trans (pow_le_pow_right₀ hQ1 hexp) hS
    linarith
  have hr : (q : ℝ) ^ (6 * n) / oS ≤ 4 / (q : ℝ) ^ (2 * n + 6) := by
    rw [div_le_div_iff₀ hS0 (by positivity), ← pow_add]
    have : 6 * n + (2 * n + 6) = 8 * n + 6 := by ring
    rw [this]; linarith
  have hr0 : 0 ≤ (q : ℝ) ^ (6 * n) / oS := by positivity
  exact tail_core n q hn hq hcase E J1 tauOut k h m1 _ hE0 hE hJ hk0 hk hh0 hh hm1 hr0 hr hτ0 hτ

end HerzogSchoenheim.Tail

#print axioms HerzogSchoenheim.Tail.tail_core
#print axioms HerzogSchoenheim.Tail.tail_nonunitary
#print axioms HerzogSchoenheim.Tail.tail_unitary
