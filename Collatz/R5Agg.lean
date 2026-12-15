import Collatz.Basic

/-!
# R5Agg：R5 断言 P 及其私有引理

本文件为 R5 阶段新增文件，`Collatz/Basic.lean` 一行不动（MD5 锁定 `aa6b7939…`）。
H0/H1/G1/G2 与断言 P 全部作为本文件私有引理，名称统一加 `r5_` 前缀防撞名。
归属依据：R5_P_断言_v2.md §六 方案 (b)。
编译证据：回执 olean 清单出现 `.lake/build/lib/lean/Collatz/R5Agg.olean`。
-/

namespace Collatz

/-- 奇数必不小于 1。`IsOdd` 是 `Collatz` 命名空间内的 def，
须先 `unfold` 再交 `omega`。 -/
theorem r5_one_le_of_isOdd {n : Nat} (h : IsOdd n) : 1 ≤ n := by
  unfold IsOdd at h
  omega

/-- 两个正数之积仍正（`1 ≤` 形态，供 G2 的乘积下界使用）。 -/
theorem r5_mul_pos {a b : Nat} (ha : 1 ≤ a) (hb : 1 ≤ b) : 1 ≤ a * b := by
  have h : 0 < a * b := Nat.mul_pos (by omega) (by omega)
  omega

/-- G1：`1 ≤ k → v2 (2*k) = v2 k + 1`。
真本 `v2_two_mul_succ` 参数强制 `u+1` 形态，故先由 `1 ≤ k` 取 `k = u+1` 再转。 -/
theorem r5_v2_two_mul {k : Nat} (hk : 1 ≤ k) : v2 (2 * k) = v2 k + 1 := by
  have hex : ∃ u, k = u + 1 := ⟨k - 1, by omega⟩
  cases hex with
  | intro u hu => rw [hu]; exact v2_two_mul_succ u

/-- 私有辅助：`0 < 2 ^ k`。只用 `Nat.pow_succ` 与 `Nat.mul_pos`，
不用 `Nat.pow_pos`——后者的参数形态是首次编译失败（38:48）的唯一根因。 -/
theorem r5_two_pow_pos (k : Nat) : 0 < 2 ^ k := by
  induction k with
  | zero => decide
  | succ k ih =>
      rw [Nat.pow_succ]
      exact Nat.mul_pos ih (by decide)

/-- G2：`v2 (2^k * m) = k + v2 m`（`m > 0` 时成立）。
零处约定 `v2 0 = 0`，故 `m = 0` 时命题不真，前提 `0 < m` 不可去。 -/
theorem r5_v2_pow_two_mul (k m : Nat) (hm : 0 < m) : v2 (2 ^ k * m) = k + v2 m := by
  induction k with
  | zero => simp
  | succ k ih =>
      have hpos : 0 < 2 ^ k * m := Nat.mul_pos (r5_two_pow_pos k) hm
      obtain ⟨u, hu⟩ : ∃ u, 2 ^ k * m = u + 1 := ⟨2 ^ k * m - 1, by omega⟩
      have h2 : 2 ^ (k + 1) * m = 2 * (2 ^ k * m) := by
        rw [Nat.pow_succ]
        ac_rfl
      rw [h2, hu, v2_two_mul_succ, ← hu, ih]
      omega

/-- 断言 P：段长 `s` 由 `n` 唯一确定——`n + 1 = 2^s * m` 且 `m` 奇时，`s = v2 (n + 1)`。
供 R5 一律以 `s := v2 (n + 1)` 函数式绑定（CH-128 第 7 条修法）。 -/
theorem r5_bind_s_eq_v2 {n s m : Nat} (h : Decomp n s m) : s = v2 (n + 1) := by
  unfold Decomp at h
  obtain ⟨he, hodd⟩ := h
  have hmpos : 0 < m := by
    unfold IsOdd at hodd
    omega
  rw [he, r5_v2_pow_two_mul s m hmpos, v2_odd hodd]
  omega

end Collatz
