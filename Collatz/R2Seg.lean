/-
  Collatz 形式化线 · R2 段判据 v5（R4 攻坚 · 零外部依赖）
  ==================================================================
  仓库路径：Collatz/R2Seg.lean
  依赖：仅 Collatz.Basic（复用 v2 / v2_succ / v2_odd / IsOdd /
        pow_v2_mul_div_self / v2_div_pow_v2 / one_le_pow_two / one_le_pow_three /
        pow_three_pos / v2_eq_zero_iff）。
  对齐：leanprover/lean4 v4.35.0；lakefile 未声明 Mathlib 依赖。

  v5 相对 v4 的全部改动（不动任何 theorem 陈述，不新增数学内容）：
    · 移除全部 `set x := e with hx`。`set` 战术来自 Mathlib，零依赖环境下
      不存在；一律改为 `have hx : e = e := rfl` 等式或直接内联展开。
    · 移除 `Nat.pow_pos`（亦为 Mathlib）。`0 < 2 ^ k` 一律改用 Basic 内的
      `one_le_pow_two`（1 ≤ 2 ^ k）配 `omega` 闭合；`0 < 3 ^ k` 用 `pow_three_pos`。
    · Dseg_odd 的奇部证明保持 v4 写法（已用 v2_div_pow_v2 + v2_eq_zero_iff 闭合）。
    · 全文不存在 sorry 与未证声明；是否编译通过以本次 CI 回执为准。
    · 全程零 Mathlib：仅用 Lean Core（Nat.*）与 omega。无 Mathlib 下缺失的
      v₂ 整除性理论，由 Collatz.Basic 内自证的 dvd_pow_v2、pow_v2_mul_div_self、
      v2_div_pow_v2 三条补齐，(A)(C) 主证只依赖这三条与 omega。
-/
import Collatz.Basic

namespace Collatz
namespace R2


/-- (T1) 段末偶值的 2 幂分解：t = 2^{vseg} · Dseg。
  证明：展开 Dseg 与 vseg 后直接取 pow_v2_mul_div_self；该式由 dvd_pow_v2 配
  Nat.div_mul_cancel 得到，整除性在零 Mathlib 下已自证，故本体两行闭合。 -/
theorem Dseg_mul {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    3 ^ s * m - 1 = 2 ^ vseg s m * Dseg s m := by
  unfold Dseg vseg
  exact pow_v2_mul_div_self _

/-- (T2) 段末压缩像的奇部为奇数：t = 2^{vseg}·Dseg 且 t 已除尽 2 因子。
  v5：原 set q 改为 have hq（同一表达式，仅战术替换）。 -/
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
  have hq : (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1)
      = (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) := rfl
  have hdec : 3 ^ s * m - 1 = 2 ^ v2 (3 ^ s * m - 1) * ((3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1)) := by
    rw [hq]
    exact pow_v2_mul_div_self _
  have hq1 : 1 ≤ (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) := by
    by_cases h0 : (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) = 0
    · exfalso
      rw [h0, Nat.mul_zero] at hdec
      omega
    · omega
  have hvq : v2 ((3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1)) = 0 := by
    rw [hq]
    exact v2_div_pow_v2 (3 ^ s * m - 1)
  exact (v2_eq_zero_iff hq1).mp hvq

/-- (A) 段末下降精确判据：Dseg < 2^s·m−1 ↔ m·(2^{s+v}−3^s) > 2^v−1，
  两侧皆为 Nat 截断语义。证明要点：先用 T1 得 2^v·Dseg = 3^s·m−1，再用
  2^v·2^s·m = 2^{s+v}·m 把待证两侧同乘 2^v，化为不含除法的线性不等式
  D+1 < K ↔ B−1 < R；充分方向用 Nat.mul_lt_mul_of_pos_left，必要方向用
  Nat.lt_of_mul_lt_mul_left 除回 2^v，其余截断减法边界交 omega。
  v5：原 set v/D/B/K/P/Q/R 七个局部量全部改为 have rfl 等式，逻辑不变。 -/
theorem seg_descend_iff {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    Dseg s m < 2 ^ s * m - 1 ↔
      m * (2 ^ (s + vseg s m) - 3 ^ s) > 2 ^ vseg s m - 1 := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hv : vseg s m = vseg s m := rfl
  have hD : Dseg s m = Dseg s m := rfl
  have hB : 2 ^ vseg s m = 2 ^ vseg s m := rfl
  have hK : 2 ^ s * m = 2 ^ s * m := rfl
  have hP : 3 ^ s * m = 3 ^ s * m := rfl
  have hQ : 2 ^ (s + vseg s m) * m = 2 ^ (s + vseg s m) * m := rfl
  have hR : m * (2 ^ (s + vseg s m) - 3 ^ s) = m * (2 ^ (s + vseg s m) - 3 ^ s) := rfl
  have hK1 : 1 ≤ 2 ^ s * m :=
    Nat.le_trans (one_le_pow_two s) (Nat.mul_le_mul (Nat.le_refl (2 ^ s)) hm1)
  have hP1 : 1 ≤ 3 ^ s * m :=
    Nat.le_trans (one_le_pow_three s) (Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1)
  have hBpos : 0 < 2 ^ vseg s m := by
    have h1 : 1 ≤ 2 ^ vseg s m := one_le_pow_two (vseg s m)
    omega
  have hDmul : 2 ^ vseg s m * Dseg s m = 3 ^ s * m - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    rw [← hB, ← hD, ← hP] at h
    exact h.symm
  have hBK : 2 ^ vseg s m * (2 ^ s * m) = 2 ^ (s + vseg s m) * m := by
    rw [← hB, ← hK, ← hQ]
    rw [← Nat.mul_assoc, ← Nat.pow_add, Nat.add_comm]
  have hQP : 2 ^ (s + vseg s m) * m - 3 ^ s * m = m * (2 ^ (s + vseg s m) - 3 ^ s) := by
    have h1 : 2 ^ (s + vseg s m) * m = m * 2 ^ (s + vseg s m) := by rw [← hQ, Nat.mul_comm]
    have h2 : 3 ^ s * m = m * 3 ^ s := by rw [← hP, Nat.mul_comm]
    rw [h1, h2, ← hR, ← Nat.mul_sub_left_distrib]
  have hcore : Dseg s m < 2 ^ s * m - 1 ↔ 2 ^ vseg s m - 1 < m * (2 ^ (s + vseg s m) - 3 ^ s) := by
    constructor
    · intro hL
      have h1 : Dseg s m + 1 < 2 ^ s * m := by omega
      have h2 : 2 ^ vseg s m * (Dseg s m + 1) < 2 ^ vseg s m * (2 ^ s * m) :=
        Nat.mul_lt_mul_of_pos_left h1 hBpos
      have h3 : 2 ^ vseg s m * (Dseg s m + 1) = 3 ^ s * m - 1 + 2 ^ vseg s m := by
        rw [Nat.mul_add, hDmul, Nat.mul_one]
      have h4 : 3 ^ s * m - 1 + 2 ^ vseg s m < 2 ^ (s + vseg s m) * m := by
        rw [← h3, hBK]
        exact h2
      have h5 : 2 ^ vseg s m - 1 < 2 ^ (s + vseg s m) * m - 3 ^ s * m := by omega
      rwa [hQP] at h5
    · intro hR'
      have h5 : 2 ^ vseg s m - 1 < 2 ^ (s + vseg s m) * m - 3 ^ s * m := by
        rw [hQP]
        exact hR'
      have h4 : 3 ^ s * m - 1 + 2 ^ vseg s m < 2 ^ (s + vseg s m) * m := by omega
      have h3 : 2 ^ vseg s m * (Dseg s m + 1) = 3 ^ s * m - 1 + 2 ^ vseg s m := by
        rw [Nat.mul_add, hDmul, Nat.mul_one]
      have h2 : 2 ^ vseg s m * (Dseg s m + 1) < 2 ^ vseg s m * (2 ^ s * m) := by
        rw [← h3, hBK]
        exact h4
      have h1 : Dseg s m + 1 < 2 ^ s * m := Nat.lt_of_mul_lt_mul_left h2
      omega
  exact hcore

/-- (T5) 辅助幂不等式：s ≥ 2 时 2^{s+1} ≤ 3^s。为 (C) 上升性服务。
  证明：对 s 做普通归纳，归纳步由单调引理 step 承担（两侧分别乘 2 与乘 3，
  用 Nat.mul_le_mul 及 2 ≤ 3）；s = 0、1 被前提 2 ≤ s 排除，s = 2 交 decide。
  本引理 v4 即无 set，v5 原样保留。 -/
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
  2·2^s·m ≤ 3^s·m。两条线性关系交给 omega，即推出 Dseg > 2^s·m−1。
  v5：原 set K/P/D 三个局部量改为 have rfl 等式（hD 实为 definitional）。 -/
theorem seg_rise {s m : Nat} (hs2 : 2 ≤ s) (hm : IsOdd m) (hv : vseg s m = 1) :
    Dseg s m > 2 ^ s * m - 1 := by
  have hs : 1 ≤ s := by omega
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hK : 2 ^ s * m = 2 ^ s * m := rfl
  have hP : 3 ^ s * m = 3 ^ s * m := rfl
  have hD : Dseg s m = Dseg s m := rfl
  have hK1 : 1 ≤ 2 ^ s * m :=
    Nat.le_trans (one_le_pow_two s) (Nat.mul_le_mul (Nat.le_refl (2 ^ s)) hm1)
  have hP1 : 1 ≤ 3 ^ s * m :=
    Nat.le_trans (one_le_pow_three s) (Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1)
  have hDmul : 2 * Dseg s m = 3 ^ s * m - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    rw [← hD, ← hP, hv] at h
    simpa using h.symm
  have hKP : 2 * (2 ^ s * m) ≤ 3 ^ s * m := by
    rw [← hK, ← hP]
    have hpow : 2 * 2 ^ s = 2 ^ (s + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
    have h2 : 2 * (2 ^ s * m) = 2 ^ (s + 1) * m := by
      rw [← Nat.mul_assoc, hpow]
    rw [h2]
    exact Nat.mul_le_mul (pow_two_le_three s hs2) (Nat.le_refl m)
  omega

end R2
end Collatz
