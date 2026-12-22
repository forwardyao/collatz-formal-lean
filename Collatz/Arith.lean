/-
  Collatz.Arith
  通用算术引理：零 Mathlib，仅依赖 Lean Core（Init）。
  自 Collatz.Basic 拆出，供各模块复用；本文件不 import 任何 Collatz 模块。
-/ 
import Init

namespace Collatz

/-- 任意 n 满足 n < 2^n。 -/
theorem lt_two_pow : ∀ n : Nat, n < 2 ^ n := by
  intro n
  induction n with
  | zero => decide
  | succ k ih =>
      rw [Nat.pow_succ]
      cases k with
      | zero => decide
      | succ m =>
          have h2 : (m + 1) * 2 < 2 ^ (m + 1) * 2 :=
            Nat.mul_lt_mul_of_pos_right ih (by decide)
          have h3 : m + 2 ≤ (m + 1) * 2 := by omega
          omega

/-- 2 的正幂至少为 1。 -/
theorem one_le_pow_two (j : Nat) : 1 ≤ 2 ^ j := by
  induction j with
  | zero => simp
  | succ j ih =>
      rw [Nat.pow_succ]
      omega

/-! ### R7-3 v4 辅助引理块（替换 v3 同名段） -/

/-- 正指数的 2 的幂为偶：`1 ≤ k` 时 `2 ^ k % 2 = 0`。 -/
theorem two_pow_mod_two {k : Nat} (hk : 1 ≤ k) : 2 ^ k % 2 = 0 := by
  cases k with
  | zero => exact absurd hk (by omega)
  | succ k' =>
      rw [Nat.pow_succ, Nat.mul_mod, Nat.mod_self, Nat.mul_zero, Nat.zero_mod]

/-- `1 ≤ a` 时 `b ≤ a * b`（乘法单调性的零依赖替身）。 -/
theorem le_mul_of_one_le_left {a b : Nat} (ha : 1 ≤ a) : b ≤ a * b := by
  cases a with
  | zero => exact absurd ha (by omega)
  | succ a' =>
      rw [Nat.succ_mul]
      omega

/-- `1 ≤ b` 时 `a ≤ a * b`（同上，另一侧）。 -/
theorem le_mul_of_one_le_right {a b : Nat} (hb : 1 ≤ b) : a ≤ a * b := by
  cases b with
  | zero => exact absurd hb (by omega)
  | succ b' =>
      rw [Nat.mul_succ]
      omega

/-- `1 ≤ k` 时 `2 ≤ 2 ^ k`。 -/
theorem two_le_two_pow {k : Nat} (hk : 1 ≤ k) : 2 ≤ 2 ^ k := by
  cases k with
  | zero => exact absurd hk (by omega)
  | succ k' =>
      rw [Nat.pow_succ]
      have h1 : 1 ≤ 2 ^ k' := one_le_pow_two k'
      omega

end Collatz
