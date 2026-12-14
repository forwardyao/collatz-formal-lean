/-
  Collatz 形式化线 · R1 陈述 v1.1（零外部依赖 · CI 修正版）
  ==================================================================
  依赖：仅 Collatz.Basic（复用 v2_succ / v2_odd），不引入 Mathlib。
  对齐：leanprover/lean4 v4.35.0；lakefile.toml 未声明 Mathlib 依赖。

  编译状态：v1 经 CI 判红后修正为 v1.1，**尚未验证**。是否成立以 CI 回执为准。

  内容：
    (i)  段末链显式式        —— chain_formula / chain_odd / chain_end_even
    (ii) v₂ 与 mod 4 的等价 —— r1_v2
  刻意不含 (iii) 判别力封顶：属元层面判断，不进形式化。

  v1 → v1.1 修正记录（依据 CI 报错逐条）：
    1. 弃用 Nat.pow_pos，改自建 pow_two_pos / pow_three_pos（7 处）。
    2. isOdd_mul 末尾 decide 多余，删除。
    3. chain_formula 零步分支加 show，使 Aiter 0 n 显式化归为 n。
    4. chain_odd 补前提 hs : 1 ≤ s —— 原陈述在 s = 0 时不成立。
    5. v2_eq_zero_iff 弃用 by_contra，改 Nat.mod_lt 分类讨论。
    6. three_pow_mod_four 两处 decide 多余，删除。
-/
import Collatz.Basic

namespace Collatz
namespace R1

/-! ### R1 专用定义 -/

/-- R1 的奇步压缩映射：A x = (3x+1)/2。 -/
def A (x : Nat) : Nat := (3 * x + 1) / 2

/-- 显式迭代，避免依赖 Function.iterate 的引理名。 -/
def Aiter : Nat → Nat → Nat
  | 0, x => x
  | j + 1, x => A (Aiter j x)

/-- 偶数性：与 Basic.lean 的 IsOdd 同一口径（取模判断）。 -/
def IsEven (n : Nat) : Prop := n % 2 = 0

/-! ### 幂与乘积的基本事实 -/

theorem one_le_pow_two (k : Nat) : 1 ≤ 2 ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
      rw [Nat.pow_succ]
      omega

theorem one_le_pow_three (j : Nat) : 1 ≤ 3 ^ j := by
  induction j with
  | zero => simp
  | succ j ih =>
      rw [Nat.pow_succ]
      omega

theorem pow_two_pos (k : Nat) : 0 < 2 ^ k := by
  have h := one_le_pow_two k
  omega

theorem pow_three_pos (j : Nat) : 0 < 3 ^ j := by
  have h := one_le_pow_three j
  omega

/-- k ≥ 1 时把 2^k 拆出一个因子 2。 -/
theorem pow_two_eq_two_mul {k : Nat} (h : 1 ≤ k) : 2 ^ k = 2 * 2 ^ (k - 1) := by
  cases k with
  | zero => omega
  | succ k =>
      have h1 : k + 1 - 1 = k := by omega
      rw [h1, Nat.pow_succ, Nat.mul_comm]

theorem isEven_mul {a b : Nat} (ha : IsEven a) : IsEven (a * b) := by
  unfold IsEven at *
  rw [Nat.mul_mod, ha]
  simp

theorem isEven_pow_two {k : Nat} (h : 1 ≤ k) : IsEven (2 ^ k) := by
  unfold IsEven
  rw [pow_two_eq_two_mul h]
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

theorem isOdd_of_isEven_sub_one {a : Nat} (ha : 1 ≤ a) (he : IsEven a) : IsOdd (a - 1) := by
  unfold IsEven at he
  unfold IsOdd
  omega

theorem isEven_of_isOdd_sub_one {a : Nat} (ha : 1 ≤ a) (ho : IsOdd a) : IsEven (a - 1) := by
  unfold IsOdd at ho
  unfold IsEven
  omega

/-! ### (i) 段末链显式式 -/

/-- 单步：t ≥ 1 时 A (2t-1) = 3t-1。 -/
theorem A_two_mul_sub_one {t : Nat} (ht : 1 ≤ t) : A (2 * t - 1) = 3 * t - 1 := by
  unfold A
  have h : 3 * (2 * t - 1) + 1 = 2 * (3 * t - 1) := by omega
  rw [h]
  omega

/-- 链式递推一步：3^j·2^(s−j)·m−1 → 3^(j+1)·2^(s−j−1)·m−1。 -/
theorem A_chain_step {s m j : Nat} (hj : j < s) (hm : 1 ≤ m) :
    A (3 ^ j * 2 ^ (s - j) * m - 1) = 3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m - 1 := by
  have hk : 1 ≤ s - j := by omega
  have hp : 2 ^ (s - j) = 2 * 2 ^ (s - j - 1) := pow_two_eq_two_mul hk
  have ht : 1 ≤ 3 ^ j * 2 ^ (s - j - 1) * m := by
    have h3 : 0 < 3 ^ j := pow_three_pos j
    have h2 : 0 < 2 ^ (s - j - 1) := pow_two_pos (s - j - 1)
    have hm0 : 0 < m := by omega
    have hpos : 0 < 3 ^ j * 2 ^ (s - j - 1) * m := Nat.mul_pos (Nat.mul_pos h3 h2) hm0
    omega
  have hx : 3 ^ j * 2 ^ (s - j) * m - 1 = 2 * (3 ^ j * 2 ^ (s - j - 1) * m) - 1 := by
    rw [hp]
    congr 1
    ac_rfl
  rw [hx, A_two_mul_sub_one ht]
  have hsj : s - (j + 1) = s - j - 1 := by omega
  rw [hsj, Nat.pow_succ]
  congr 1
  ac_rfl

/-- (i) 主式：j ≤ s 时 A^j(n) = 3^j·2^(s−j)·m − 1。 -/
theorem chain_formula {n s m : Nat} (hm : 1 ≤ m) (hn : n = 2 ^ s * m - 1) :
    ∀ j, j ≤ s → Aiter j n = 3 ^ j * 2 ^ (s - j) * m - 1 := by
  intro j
  induction j with
  | zero =>
      intro _
      show n = 3 ^ 0 * 2 ^ (s - 0) * m - 1
      rw [hn]
      simp
  | succ j ih =>
      intro hj
      have hj' : j ≤ s := by omega
      have hjs : j < s := by omega
      show A (Aiter j n) = 3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m - 1
      rw [ih hj']
      exact A_chain_step hjs hm

/-- (i) 段内（j ≤ s−1）每一项为奇数。需 s ≥ 1，s = 0 时结论不成立。 -/
theorem chain_odd {s m j : Nat} (_hs : 1 ≤ s) (hj : j ≤ s - 1) (hm : 1 ≤ m) :
    IsOdd (3 ^ j * 2 ^ (s - j) * m - 1) := by
  have hk : 1 ≤ s - j := by omega
  have he2 : IsEven (2 ^ (s - j)) := isEven_pow_two hk
  have he0 : IsEven (2 ^ (s - j) * (3 ^ j * m)) := isEven_mul he2
  have heq : 3 ^ j * 2 ^ (s - j) * m = 2 ^ (s - j) * (3 ^ j * m) := by ac_rfl
  have he : IsEven (3 ^ j * 2 ^ (s - j) * m) := by rw [heq]; exact he0
  have hpos : 1 ≤ 3 ^ j * 2 ^ (s - j) * m := by
    have h3 : 0 < 3 ^ j := pow_three_pos j
    have h2 : 0 < 2 ^ (s - j) := pow_two_pos (s - j)
    have hm0 : 0 < m := by omega
    have hp : 0 < 3 ^ j * 2 ^ (s - j) * m := Nat.mul_pos (Nat.mul_pos h3 h2) hm0
    omega
  exact isOdd_of_isEven_sub_one hpos he

/-- (i) 段末：A^s(n) = 3^s·m − 1 为偶数。 -/
theorem chain_end_even {s m : Nat} (_hs : 1 ≤ s) (hm : IsOdd m) :
    IsEven (3 ^ s * m - 1) := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hodd : IsOdd (3 ^ s * m) := isOdd_mul (isOdd_pow_three s) hm
  have hpos : 1 ≤ 3 ^ s * m := by
    have h3 : 0 < 3 ^ s := pow_three_pos s
    have hm0 : 0 < m := by omega
    have hp : 0 < 3 ^ s * m := Nat.mul_pos h3 hm0
    omega
  exact isEven_of_isOdd_sub_one hpos hodd

/-! ### (ii) v₂ 与 mod 4 的等价 -/

theorem v2_zero : v2 0 = 0 := by rw [v2]

theorem v2_pos_of_isEven {n : Nat} (hn : 1 ≤ n) (he : IsEven n) : 0 < v2 n := by
  cases n with
  | zero => omega
  | succ k =>
      unfold IsEven at he
      rw [v2_succ, ite_eq_left he]
      omega

theorem v2_eq_zero_iff {n : Nat} (hn : 1 ≤ n) : v2 n = 0 ↔ IsOdd n := by
  constructor
  · intro hz
    unfold IsOdd
    have hlt : n % 2 < 2 := Nat.mod_lt n (by decide : (0 : Nat) < 2)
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
      · rw [ite_eq_left he]
        have hy : 1 ≤ (k + 1) / 2 := by omega
        have hstep : v2 ((k + 1) / 2) + 1 = 1 ↔ v2 ((k + 1) / 2) = 0 := by
          constructor <;> intro h <;> omega
        rw [hstep, v2_eq_zero_iff hy]
        unfold IsOdd
        omega
      · rw [ite_eq_right he]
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

/-- (ii) R1 的 v₂ 判据。 -/
theorem r1_v2 {s m : Nat} (_hs : 1 ≤ s) (hm : IsOdd m) :
    v2 (3 ^ s * m - 1) = 1 ↔ (s % 2 = 0 ∧ m % 4 = 3) ∨ (s % 2 = 1 ∧ m % 4 = 1) := by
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
  exact (v2_eq_one_iff_mod_four hK).trans ((sub_one_mod_four hx).trans (three_pow_mul_mod_four hm))

end R1
end Collatz
