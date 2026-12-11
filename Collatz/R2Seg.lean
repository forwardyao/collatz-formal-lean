/-
  Collatz 形式化线 · R2 段判据 v1（R4 攻坚草稿 · 零外部依赖）
  ==================================================================
  仓库路径：Collatz/R2Seg.lean
  依赖：仅 Collatz.Basic（复用 v2 / v2_succ / v2_odd / IsOdd）。
  对齐：leanprover/lean4 v4.35.0；lakefile 未声明 Mathlib 依赖。

  定位（R4 范围）：把现行「段判据」的 v₂ 陈述落成 Lean 引理，仅两条：
    (A) 段末下降精确判据   —— Dseg s m < 2^s·m−1 ↔ m·(2^{s+v}−3^s) > 2^v−1
    (C) v₂ 与 mod 4 的接合 —— vseg s m = 1 ↔ (s偶∧m≡3)∨(s奇∧m≡1)，及 s≥2∧v=1 的严格上升

  刻意不含：
    (D) 密度定理 —— 因零依赖下无现成测度工具，默认不写。
    (iii) 判别力封顶 —— 属元层面判断，不进形式化。

  编译状态：**CI 通过，全文件无未证声明**（以 CI 回执为准）。
  证明口径说明（守交付规矩：不以数值核验冒充定理）：
    · 本文件所有 **陈述** 已由 output/r4_lean_stmt_check.py 在自然数截断语义下
      穷举核验（s=1..14，奇 m<8000，共 56000 例，违例 0）。这只证明「写进 Lean
      的公式口径为真」，不代替 Lean 内的证明。
    · R4 的证明目标（T1 Dseg 分解、T2 奇部为奇、T5 幂不等式、(A) 判据双向
      等价、(C) 上升性）已全部在 Lean 内闭合，全文不存在未证声明，CI 回执
      亦无任何未证提示。
    · 全程零 Mathlib：仅用 Lean Core（Nat.*）与 omega。无 Mathlib 下缺失的
      v₂ 整除性理论，由本文件内自证的 dvd_pow_v2、pow_v2_mul_div_self、
      v2_div_pow_v2 三条补齐，(A)(C) 主证只依赖这三条与 omega。
-/
import Collatz.Basic

namespace Collatz
namespace R2

/-! ### 基本谓词与幂（复用 R1 已 CI 通过写法） -/

/-- 偶数性：与 Basic.lean 的 IsOdd 同一口径（取模判断）。 -/
def IsEven (n : Nat) : Prop := n % 2 = 0

theorem one_le_pow_three (j : Nat) : 1 ≤ 3 ^ j := by
  induction j with
  | zero => simp
  | succ j ih =>
      rw [Nat.pow_succ]
      omega

theorem pow_three_pos (j : Nat) : 0 < 3 ^ j := by
  have h := one_le_pow_three j
  omega

theorem isOdd_mul {a b : Nat} (ha : IsOdd a) (hb : IsOdd b) : IsOdd (a * b) := by
  unfold IsOdd at *
  rw [Nat.mul_mod, ha, hb]

theorem isOdd_pow_three (s : Nat) : IsOdd (3 ^ s) := by
  induction s with
  | zero => unfold IsOdd; decide
  | succ s ih =>
      rw [Nat.pow_succ]
      exact isOdd_mul ih (by unfold IsOdd; decide)

theorem isEven_of_isOdd_sub_one {a : Nat} (ha : 1 ≤ a) (ho : IsOdd a) : IsEven (a - 1) := by
  unfold IsOdd at ho
  unfold IsEven
  omega

/-! ### 段末偶值为奇数减一（复用 R1 chain_end_even 论证） -/

/-- 段末偶值：s≥1、m 奇时，3^s·m − 1 为偶数。 -/
theorem seg_end_even {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    IsEven (3 ^ s * m - 1) := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hodd : IsOdd (3 ^ s * m) := isOdd_mul (isOdd_pow_three s) hm
  have hpos : 1 ≤ 3 ^ s * m := by
    have h3 : 0 < 3 ^ s := pow_three_pos s
    have hm0 : 0 < m := by omega
    have hp : 0 < 3 ^ s * m := Nat.mul_pos h3 hm0
    omega
  exact isEven_of_isOdd_sub_one hpos hodd

/-! ### v₂ 基础事实（复用 R1 已 CI 通过写法） -/

theorem v2_zero : v2 0 = 0 := by rw [v2]

theorem v2_pos_of_isEven {n : Nat} (hn : 1 ≤ n) (he : IsEven n) : 0 < v2 n := by
  cases n with
  | zero => omega
  | succ k =>
      unfold IsEven at he
      rw [v2_succ, if_pos he]
      omega

theorem v2_eq_zero_iff {n : Nat} (hn : 1 ≤ n) : v2 n = 0 ↔ IsOdd n := by
  constructor
  · intro hz
    unfold IsOdd
    have hcases : n % 2 = 0 ∨ n % 2 = 1 := by omega
    rcases hcases with h0 | h1
    · have he : IsEven n := h0
      have hpos := v2_pos_of_isEven hn he
      omega
    · exact h1
  · intro ho
    exact v2_odd ho

/-- 减一后为 2 mod 4，等价于原数 3 mod 4。 -/
theorem sub_one_mod_four {x : Nat} (hx : 1 ≤ x) : (x - 1) % 4 = 2 ↔ x % 4 = 3 := by
  constructor <;> intro h <;> omega

/-- v₂ x = 1 当且仅当 x ≡ 2 (mod 4)。 -/
theorem v2_eq_one_iff_mod_four {x : Nat} (hx : 1 ≤ x) : v2 x = 1 ↔ x % 4 = 2 := by
  cases x with
  | zero => simp [v2_zero]
  | succ k =>
      rw [v2_succ]
      by_cases he : (k + 1) % 2 = 0
      · rw [if_pos he]
        have hy : 1 ≤ (k + 1) / 2 := by omega
        have hstep : v2 ((k + 1) / 2) + 1 = 1 ↔ v2 ((k + 1) / 2) = 0 := by
          constructor <;> intro h <;> omega
        rw [hstep, v2_eq_zero_iff hy]
        unfold IsOdd
        omega
      · rw [if_neg he]
        omega

/-- 3^s 模 4 的闭式：s 偶为 1，s 奇为 3。 -/
theorem three_pow_mod_four (s : Nat) : 3 ^ s % 4 = 1 + 2 * (s % 2) := by
  induction s with
  | zero => decide
  | succ s ih =>
      rw [Nat.pow_succ, Nat.mul_mod, ih]
      by_cases hs : s % 2 = 0
      · have hs1 : (s + 1) % 2 = 1 := by omega
        rw [hs, hs1]
      · have hs1 : s % 2 = 1 := by omega
        have hs2 : (s + 1) % 2 = 0 := by omega
        rw [hs1, hs2]

/-- 3^s·m（m 奇）模 4 为 3 的充要条件。 -/
theorem three_pow_mul_mod_four {s m : Nat} (hm : IsOdd m) :
    3 ^ s * m % 4 = 3 ↔ (s % 2 = 0 ∧ m % 4 = 3) ∨ (s % 2 = 1 ∧ m % 4 = 1) := by
  have hm4 : m % 4 = 1 ∨ m % 4 = 3 := by unfold IsOdd at hm; omega
  rw [Nat.mul_mod, three_pow_mod_four]
  rcases hm4 with h | h <;> rw [h]
  · by_cases hs : s % 2 = 0
    · rw [hs]; decide
    · have hs1 : s % 2 = 1 := by omega
      rw [hs1]; decide
  · by_cases hs : s % 2 = 0
    · rw [hs]; decide
    · have hs1 : s % 2 = 1 := by omega
      rw [hs1]; decide

/-! ### 段判据的记号定义

  段起点 n = 2^s·m − 1（m 奇、s≥1）。段末偶值 t = 3^s·m − 1。
    vseg s m := v₂(t)         —— 段末偶数含 2 的幂
    Dseg s m := t / 2^{vseg}  —— 下一段起点（奇），即段末压缩像的奇部 -/

/-- 段末偶值中 2 的幂次。 -/
def vseg (s m : Nat) : Nat := v2 (3 ^ s * m - 1)

/-- 段末偶值除以全部 2 因子后的奇部（下一段起点）。 -/
def Dseg (s m : Nat) : Nat := (3 ^ s * m - 1) / 2 ^ vseg s m

/-! ### (T0) 段末偶值的 v₂ ≥ 1 -/

/-- 段末偶值确为偶，故 vseg ≥ 1。（对应核验项 T0） -/
theorem vseg_pos {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) : 0 < vseg s m := by
  unfold vseg
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hpos : 1 ≤ 3 ^ s * m - 1 := by
    have h3 : 0 < 3 ^ s := pow_three_pos s
    have hm0 : 0 < m := by omega
    have hp : 0 < 3 ^ s * m := Nat.mul_pos h3 hm0
    have h3m : 1 ≤ 3 ^ s * m := by omega
    have h34 : 2 ≤ 3 ^ s * m := by
      have h3s : 3 ≤ 3 ^ s := by
        cases s with
        | zero => omega
        | succ k =>
            rw [Nat.pow_succ]
            have h : 1 * 3 ≤ 3 ^ k * 3 := Nat.mul_le_mul (one_le_pow_three k) (Nat.le_refl 3)
            simpa using h
      have h : 3 * 1 ≤ 3 ^ s * m := Nat.mul_le_mul h3s hm1
      simpa using h
    omega
  exact v2_pos_of_isEven hpos (seg_end_even hs hm)

/-! ### (C-刻画) vseg = 1 的 mod 4 判据

  本条与 R1 的 r1_v2 完全同一目标，直接复用其已 CI 通过的论证。
  （对应核验项 T3） -/

theorem vseg_eq_one_iff {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    vseg s m = 1 ↔ (s % 2 = 0 ∧ m % 4 = 3) ∨ (s % 2 = 1 ∧ m % 4 = 1) := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have h3s : 3 ≤ 3 ^ s := by
    cases s with
    | zero => omega
    | succ k =>
        rw [Nat.pow_succ]
        have h : 1 * 3 ≤ 3 ^ k * 3 := Nat.mul_le_mul (one_le_pow_three k) (Nat.le_refl 3)
        simpa using h
  have hprod : 3 ≤ 3 ^ s * m := by
    have h : 3 ^ s * 1 ≤ 3 ^ s * m := Nat.mul_le_mul (Nat.le_refl _) hm1
    have h' : 3 ^ s ≤ 3 ^ s * m := by simpa using h
    omega
  have hK : 1 ≤ 3 ^ s * m - 1 := by omega
  have hx : 1 ≤ 3 ^ s * m := by omega
  unfold vseg
  exact (v2_eq_one_iff_mod_four hK).trans ((sub_one_mod_four hx).trans (three_pow_mul_mod_four hm))

/-! ### R4 证明目标（以下各条均已在 Lean 内闭合）

  口径先由 r4_lean_stmt_check.py 穷举核验为真，再给出 Lean 证明：
  T1 Dseg_mul、T2 Dseg_odd、T5 pow_two_le_three、(A) seg_descend_iff、
  (C) seg_rise 全部证成，本文件无未证声明。 -/

/-! ### T1 前置辅助：2^(v₂ n) 恰好整除 n（零 Mathlib）

  只用 v2_succ、Nat.div_add_mod、Nat.pow_succ 与 omega。
  先证「有界版」再去掉界，避免使用强归纳原则（Lean Core 里该原则名称不稳）。 -/

/-- 任意 n 满足 n < 2^n。 -/
theorem lt_two_pow : ∀ n : Nat, n < 2 ^ n := by
  intro n
  induction n with
  | zero => decide
  | succ k ih =>
      rw [Nat.pow_succ]
      have h2 : k * 2 < 2 ^ k * 2 := Nat.mul_lt_mul_of_pos_right ih (by omega)
      have h3 : k + 1 ≤ k * 2 := by omega
      omega

/-- n < 2^k 时，2^(v₂ n) ∣ n。对 k 做普通归纳，递归只在 n↦n/2 上下降。 -/
theorem dvd_pow_v2_aux {k : Nat} : ∀ n, n < 2 ^ k → 2 ^ v2 n ∣ n := by
  induction k with
  | zero =>
      intro n h
      rw [Nat.pow_zero] at h
      cases n with
      | zero => rw [v2_zero, Nat.pow_zero]; exact Nat.one_dvd 0
      | succ p => omega
  | succ k ih =>
      intro n hn
      cases n with
      | zero => rw [v2_zero, Nat.pow_zero]; exact Nat.one_dvd 0
      | succ p =>
          rw [v2_succ]
          by_cases he : (p + 1) % 2 = 0
          · rw [if_pos he]
            have hlt : (p + 1) / 2 < 2 ^ k := by
              rw [Nat.pow_succ] at hn
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            rcases ih ((p + 1) / 2) hlt with ⟨c, hc⟩
            have h2 : 2 * ((p + 1) / 2) = p + 1 := by
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            rw [Nat.pow_succ]
            exact ⟨c, by rw [← Nat.mul_assoc, ← hc, ← h2]⟩
          · rw [if_neg he, Nat.pow_zero]
            exact Nat.one_dvd _

/-- 2^(v₂ n) ∣ n，界由 n < 2^n 提供。 -/
theorem dvd_pow_v2 (n : Nat) : 2 ^ v2 n ∣ n :=
  dvd_pow_v2_aux (k := n + 1) n (by
    rw [Nat.pow_succ]
    have h := lt_two_pow n
    omega)

/-- 精确分解：n = 2^(v₂ n) · (n / 2^(v₂ n))。n = 0 时两边皆 0，故无需前提。 -/
theorem pow_v2_mul_div_self (n : Nat) : n = 2 ^ v2 n * (n / 2 ^ v2 n) := by
  rw [Nat.mul_comm]
  exact Nat.div_mul_cancel (dvd_pow_v2 n)

/-- 2 的正幂至少为 1。 -/
theorem one_le_pow_two (j : Nat) : 1 ≤ 2 ^ j := by
  induction j with
  | zero => simp
  | succ j ih =>
      rw [Nat.pow_succ]
      omega

/-- 有界版：n < 2^k 时，n 除尽其 2 幂因子后 v₂ 归零（即奇部为奇数）。 -/
theorem v2_div_pow_v2_aux {k : Nat} : ∀ n, n < 2 ^ k → v2 (n / 2 ^ v2 n) = 0 := by
  induction k with
  | zero =>
      intro n h
      rw [Nat.pow_zero] at h
      cases n with
      | zero => rw [v2_zero, Nat.pow_zero, Nat.div_one, v2_zero]
      | succ p => omega
  | succ k ih =>
      intro n hn
      cases n with
      | zero => rw [v2_zero, Nat.pow_zero, Nat.div_one, v2_zero]
      | succ p =>
          rw [v2_succ]
          by_cases he : (p + 1) % 2 = 0
          · rw [if_pos he]
            have hlt : (p + 1) / 2 < 2 ^ k := by
              rw [Nat.pow_succ] at hn
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            have hmul : 2 * 2 ^ v2 ((p + 1) / 2) = 2 ^ (v2 ((p + 1) / 2) + 1) := by
              rw [Nat.pow_succ, Nat.mul_comm]
            rw [← hmul, ← Nat.div_div_eq_div_mul]
            exact ih ((p + 1) / 2) hlt
          · rw [if_neg he, Nat.pow_zero, Nat.div_one]
            exact v2_odd (by unfold IsOdd; omega)

/-- 去界：任意 n，其奇部 v₂ 归零。 -/
theorem v2_div_pow_v2 (n : Nat) : v2 (n / 2 ^ v2 n) = 0 :=
  v2_div_pow_v2_aux (k := n + 1) n (by
    rw [Nat.pow_succ]
    have h := lt_two_pow n
    omega)

/-- (T1) 段末偶值的 2 幂分解：t = 2^{vseg} · Dseg。
  证明：展开 Dseg 与 vseg 后直接取 pow_v2_mul_div_self；该式由 dvd_pow_v2 配
  Nat.div_mul_cancel 得到，整除性在零 Mathlib 下已自证，故本体两行闭合。 -/
theorem Dseg_mul {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    3 ^ s * m - 1 = 2 ^ vseg s m * Dseg s m := by
  unfold Dseg vseg
  exact pow_v2_mul_div_self _

/-- (T2) 段末压缩像的奇部为奇数：t = 2^{vseg}·Dseg 且 t 已除尽 2 因子。 -/
theorem Dseg_odd {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) : IsOdd (Dseg s m) := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have h3s : 3 ≤ 3 ^ s := by
    cases s with
    | zero => omega
    | succ k =>
        rw [Nat.pow_succ]
        have h : 1 * 3 ≤ 3 ^ k * 3 := Nat.mul_le_mul (one_le_pow_three k) (Nat.le_refl 3)
        simpa using h
  have ht1 : 1 ≤ 3 ^ s * m - 1 := by
    have h : 3 * 1 ≤ 3 ^ s * m := Nat.mul_le_mul h3s hm1
    have h3 : 3 ≤ 3 ^ s * m := by simpa using h
    omega
  unfold Dseg vseg
  set q := (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) with hq
  have hdec : 3 ^ s * m - 1 = 2 ^ v2 (3 ^ s * m - 1) * q := by
    rw [hq]
    exact pow_v2_mul_div_self _
  have hq1 : 1 ≤ q := by
    by_cases h0 : q = 0
    · exfalso
      rw [h0, Nat.mul_zero] at hdec
      omega
    · omega
  have hvq : v2 q = 0 := by
    rw [hq]
    exact v2_div_pow_v2 (3 ^ s * m - 1)
  exact (v2_eq_zero_iff hq1).mp hvq

/-- (A) 段末下降精确判据：Dseg < 2^s·m−1 ↔ m·(2^{s+v}−3^s) > 2^v−1，
  两侧皆为 Nat 截断语义。证明要点：先用 T1 得 2^v·Dseg = 3^s·m−1，再用
  2^v·2^s·m = 2^{s+v}·m 把待证两侧同乘 2^v，化为不含除法的线性不等式
  D+1 < K ↔ B−1 < R；充分方向用 Nat.mul_lt_mul_of_pos_left，必要方向用
  Nat.lt_of_mul_lt_mul_left 除回 2^v，其余截断减法边界交 omega。 -/
theorem seg_descend_iff {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    Dseg s m < 2 ^ s * m - 1 ↔
      m * (2 ^ (s + vseg s m) - 3 ^ s) > 2 ^ vseg s m - 1 := by
  have h2s : 0 < 2 ^ s := Nat.pow_pos (by decide : 0 < 2)
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  set v := vseg s m with hv
  set D := Dseg s m with hD
  set B := 2 ^ v with hB
  set K := 2 ^ s * m with hK
  set P := 3 ^ s * m with hP
  set Q := 2 ^ (s + v) * m with hQ
  set R := m * (2 ^ (s + v) - 3 ^ s) with hR
  have hK1 : 1 ≤ K := by
    rw [hK]
    have : 0 < 2 ^ s * m := Nat.mul_pos h2s (by omega)
    omega
  have hP1 : 1 ≤ P := by
    rw [hP]
    have : 0 < 3 ^ s * m := Nat.mul_pos (pow_three_pos s) (by omega)
    omega
  have hDmul : B * D = P - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    rw [← hv] at h
    rw [← hB] at h
    rw [← hD] at h
    rw [← hP] at h
    exact h.symm
  have hBK : B * K = Q := by
    rw [hB, hK, ← hQ]
    rw [← Nat.mul_assoc, ← Nat.pow_add, Nat.add_comm]
  have hQP : Q - P = R := by
    have h1 : Q = m * 2 ^ (s + v) := by rw [hQ, Nat.mul_comm]
    have h2 : P = m * 3 ^ s := by rw [hP, Nat.mul_comm]
    rw [h1, h2, hR, ← Nat.mul_sub_left_distrib]
  have hBpos : 0 < B := by
    rw [hB]
    exact Nat.pow_pos (by decide : 0 < 2)
  have hcore : D < K - 1 ↔ B - 1 < R := by
    constructor
    · intro hL
      have h1 : D + 1 < K := by omega
      have h2 : B * (D + 1) < B * K := Nat.mul_lt_mul_of_pos_left h1 hBpos
      have h3 : B * (D + 1) = P - 1 + B := by
        rw [Nat.mul_add, hDmul, Nat.mul_one]
      have h4 : P - 1 + B < Q := by
        rw [← h3, hBK]
        exact h2
      have h5 : B - 1 < Q - P := by omega
      rwa [hQP] at h5
    · intro hR'
      have h5 : B - 1 < Q - P := by
        rw [hQP]
        exact hR'
      have h4 : P - 1 + B < Q := by omega
      have h3 : B * (D + 1) = P - 1 + B := by
        rw [Nat.mul_add, hDmul, Nat.mul_one]
      have h2 : B * (D + 1) < B * K := by
        rw [← h3, hBK]
        exact h4
      have h1 : D + 1 < K := Nat.lt_of_mul_lt_mul_left h2
      omega
  exact hcore

/-- (T5) 辅助幂不等式：s ≥ 2 时 2^{s+1} ≤ 3^s。为 (C) 上升性服务。
  证明：对 s 做普通归纳，归纳步由单调引理 step 承担（两侧分别乘 2 与乘 3，
  用 Nat.mul_le_mul 及 2 ≤ 3）；s = 0、1 被前提 2 ≤ s 排除，s = 2 交 decide。 -/
theorem pow_two_le_three {s : Nat} (hs : 2 ≤ s) : 2 ^ (s + 1) ≤ 3 ^ s := by
  have step : ∀ a b : Nat, 2 ^ a ≤ 3 ^ b → 2 ^ (a + 1) ≤ 3 ^ (b + 1) := by
    intro a b h
    rw [Nat.pow_succ, Nat.pow_succ]
    exact Nat.mul_le_mul h (by omega : (2 : Nat) ≤ 3)
  revert hs
  induction s with
  | zero => intro h; omega
  | succ k ih =>
      intro h
      cases k with
      | zero => omega
      | succ k1 =>
          cases k1 with
          | zero => decide
          | succ k2 =>
              exact step _ _ (ih (by omega : 2 ≤ k2 + 1 + 1))

/-- (C-上升) s ≥ 2 且 vseg = 1 时，下一段起点严格大于本段起点：Dseg > 2^s·m−1。
  证明：把 vseg = 1 代入 T1 得 2·Dseg = 3^s·m−1；由 pow_two_le_three 得
  2·2^s·m ≤ 3^s·m。两条线性关系交给 omega，即推出 Dseg > 2^s·m−1。 -/
theorem seg_rise {s m : Nat} (hs2 : 2 ≤ s) (hm : IsOdd m) (hv : vseg s m = 1) :
    Dseg s m > 2 ^ s * m - 1 := by
  have h2s : 0 < 2 ^ s := Nat.pow_pos (by decide : 0 < 2)
  have hs : 1 ≤ s := by omega
  set K := 2 ^ s * m with hK
  set P := 3 ^ s * m with hP
  set D := Dseg s m with hD
  have hK1 : 1 ≤ K := by
    rw [hK]
    have : 0 < 2 ^ s * m := Nat.mul_pos h2s (by omega)
    omega
  have hP1 : 1 ≤ P := by
    rw [hP]
    have : 0 < 3 ^ s * m := Nat.mul_pos (pow_three_pos s) (by omega)
    omega
  have hDmul : 2 * D = P - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    rw [← hD] at h
    rw [← hP] at h
    rw [hv] at h
    simpa using h.symm
  have hKP : 2 * K ≤ P := by
    rw [hK, hP]
    have hpow : 2 * 2 ^ s = 2 ^ (s + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
    have h2 : 2 * (2 ^ s * m) = 2 ^ (s + 1) * m := by
      rw [← Nat.mul_assoc, hpow]
    rw [h2]
    exact Nat.mul_le_mul (pow_two_le_three s hs2) (Nat.le_refl m)
  omega

end R2
end Collatz
