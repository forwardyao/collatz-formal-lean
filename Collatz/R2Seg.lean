/-
  Collatz 形式化线 · R2 段判据 v6（R4 攻坚 · 零外部依赖）
  ==================================================================
  仓库路径：Collatz/R2Seg.lean
  依赖：仅 Collatz.Basic（复用 v2 / v2_succ / v2_odd / IsOdd /
        pow_v2_mul_div_self / v2_div_pow_v2 / one_le_pow_two / one_le_pow_three /
        pow_three_pos / v2_eq_zero_iff）。
  对齐：leanprover/lean4 v4.35.0；lakefile 未声明 Mathlib 依赖。

  v6 相对 v5 的全部改动（不动任何 theorem 陈述，不新增数学内容，只改战术）：
    · v5 L61 omega 失效：omega 读不到 ¬(q = 0) 这类否定假设，故无法推出 1 ≤ q。
      改为 exact Nat.pos_of_ne_zero h0（Nat.pos_of_ne_zero : n ≠ 0 → 0 < n，
      而 0 < q 与 1 ≤ q 定义相同，无需 omega）。
    · v5 L85 / L87 / L163 / L165 类型不匹配：Nat.mul_le_mul 的结论形状是
      n*m ≤ k*l，配 (le_refl a) 与 hm1 得到的是 a*1 ≤ a*m，不是 a ≤ a*m。
      改为先用 Nat.mul_one 把 a*1 归约为 a，再用 Nat.le_trans 接
      one_le_pow_two / one_le_pow_three；全程项级等式，不再依赖 simpa。
    · v5 L111 rewrite 失败：hBK 的形状是 2^v·(2^s·m) = 2^(s+v)·m。充分方向的目标
      右端已是 2^(s+v)·m，要把它展开成 2^v·(2^s·m) 才能接上 h2，故用 ← hBK。
    · v5 L123 rewrite 失败：必要方向的目标左端本来就是 h3 的左端，← h3 无处可改；
      改为对假设 h4 做 rw [← h3, hBK] at h4，把 h4 两端合成 h2 的形状。
    · v5 L176 实参错位：pow_two_le_three 的 s 是隐式参数，写成
      pow_two_le_three (s := s) hs2，避免把 s 当成 2 ≤ s 的证明确实传入。
    · 删除 v5 遗留的全部 `have h : X = X := rfl` 占位符以及随之而来的恒等 rw。
      这些 rw 左右两端字面相同，是空操作；删除后目标与假设均不变。
    · 全文仍零 Mathlib、零 sorry、无 set、无未证声明；是否通过以 CI 回执为准。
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
  v6：删去 hq 占位符；hq1 的非零分支改走 Nat.pos_of_ne_zero，omega 不再承担
  否定假设的推理（v5 的 omega 在此处失效）。 -/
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
  have hdec : 3 ^ s * m - 1 = 2 ^ v2 (3 ^ s * m - 1) * ((3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1)) := by
    exact pow_v2_mul_div_self _
  have hq1 : 1 ≤ (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) := by
    by_cases h0 : (3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1) = 0
    · exfalso
      rw [h0, Nat.mul_zero] at hdec
      omega
    · exact Nat.pos_of_ne_zero h0
  have hvq : v2 ((3 ^ s * m - 1) / 2 ^ v2 (3 ^ s * m - 1)) = 0 := by
    exact v2_div_pow_v2 (3 ^ s * m - 1)
  exact (v2_eq_zero_iff hq1).mp hvq

/-- (A) 段末下降精确判据：Dseg < 2^s·m−1 ↔ m·(2^{s+v}−3^s) > 2^v−1，
  两侧皆为 Nat 截断语义。证明要点：先用 T1 得 2^v·Dseg = 3^s·m−1，再用
  2^v·2^s·m = 2^{s+v}·m 把待证两侧同乘 2^v，化为不含除法的线性不等式
  D+1 < K ↔ B−1 < R；充分方向用 Nat.mul_lt_mul_of_pos_left，必要方向用
  Nat.lt_of_mul_lt_mul_left 除回 2^v，其余截断减法边界交 omega。
  v6：删去七个 rfl 占位符；hK1/hP1 补 Nat.mul_one 归约步；两处 hBK 重写按
  目标实际形状定向（充分方向 ← hBK，必要方向 rw [...] at h4）。
  注意 omega 只把 2^s·m、3^s·m 等非线性积当原子，截断减法 −1 的可减性需要
  hK1 / hP1 提供正性，这两条假设必须留在上下文里。 -/
theorem seg_descend_iff {s m : Nat} (hs : 1 ≤ s) (hm : IsOdd m) :
    Dseg s m < 2 ^ s * m - 1 ↔
      m * (2 ^ (s + vseg s m) - 3 ^ s) > 2 ^ vseg s m - 1 := by
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hK1 : 1 ≤ 2 ^ s * m := by
    have h : 2 ^ s * 1 ≤ 2 ^ s * m := Nat.mul_le_mul (Nat.le_refl (2 ^ s)) hm1
    rw [Nat.mul_one] at h
    exact Nat.le_trans (one_le_pow_two s) h
  have hP1 : 1 ≤ 3 ^ s * m := by
    have h : 3 ^ s * 1 ≤ 3 ^ s * m := Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1
    rw [Nat.mul_one] at h
    exact Nat.le_trans (one_le_pow_three s) h
  have hBpos : 0 < 2 ^ vseg s m := by
    have h1 : 1 ≤ 2 ^ vseg s m := one_le_pow_two (vseg s m)
    omega
  have hDmul : 2 ^ vseg s m * Dseg s m = 3 ^ s * m - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    exact h.symm
  have hBK : 2 ^ vseg s m * (2 ^ s * m) = 2 ^ (s + vseg s m) * m := by
    rw [← Nat.mul_assoc, ← Nat.pow_add, Nat.add_comm]
  have hQP : 2 ^ (s + vseg s m) * m - 3 ^ s * m = m * (2 ^ (s + vseg s m) - 3 ^ s) := by
    have h1 : 2 ^ (s + vseg s m) * m = m * 2 ^ (s + vseg s m) := by rw [Nat.mul_comm]
    have h2 : 3 ^ s * m = m * 3 ^ s := by rw [Nat.mul_comm]
    rw [h1, h2, ← Nat.mul_sub_left_distrib]
  have hcore : Dseg s m < 2 ^ s * m - 1 ↔ 2 ^ vseg s m - 1 < m * (2 ^ (s + vseg s m) - 3 ^ s) := by
    constructor
    · intro hL
      have h1 : Dseg s m + 1 < 2 ^ s * m := by omega
      have h2 : 2 ^ vseg s m * (Dseg s m + 1) < 2 ^ vseg s m * (2 ^ s * m) :=
        Nat.mul_lt_mul_of_pos_left h1 hBpos
      have h3 : 2 ^ vseg s m * (Dseg s m + 1) = 3 ^ s * m - 1 + 2 ^ vseg s m := by
        rw [Nat.mul_add, hDmul, Nat.mul_one]
      have h4 : 3 ^ s * m - 1 + 2 ^ vseg s m < 2 ^ (s + vseg s m) * m := by
        rw [← h3, ← hBK]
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
        rw [← h3, hBK] at h4
        exact h4
      have h1 : Dseg s m + 1 < 2 ^ s * m := Nat.lt_of_mul_lt_mul_left h2
      omega
  exact hcore

/-- (T5) 辅助幂不等式：s ≥ 2 时 2^{s+1} ≤ 3^s。为 (C) 上升性服务。
  证明：对 s 做普通归纳，归纳步由单调引理 step 承担（两侧分别乘 2 与乘 3，
  用 Nat.mul_le_mul 及 2 ≤ 3）；s = 0、1 被前提 2 ≤ s 排除，s = 2 交 decide。
  本引理 v4 起即无 set，v6 原样保留（含隐式参数 s 的写法）。 -/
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
  v6：删去 hK/hP/hD 三个 rfl 占位符（hv 与 Dseg_mul 已足够）；hK1/hP1 补
  Nat.mul_one 归约步；pow_two_le_three 的 s 改为命名实参。
  omega 侧的原子是 Dseg、2^s·m、3^s·m：目标 D > 2^s·m − 1 的可减性靠 hK1，
  2·D = 3^s·m − 1 右侧不塌成 0 靠 hP1，两条都不可省。 -/
theorem seg_rise {s m : Nat} (hs2 : 2 ≤ s) (hm : IsOdd m) (hv : vseg s m = 1) :
    Dseg s m > 2 ^ s * m - 1 := by
  have hs : 1 ≤ s := by omega
  have hm1 : 1 ≤ m := by unfold IsOdd at hm; omega
  have hK1 : 1 ≤ 2 ^ s * m := by
    have h : 2 ^ s * 1 ≤ 2 ^ s * m := Nat.mul_le_mul (Nat.le_refl (2 ^ s)) hm1
    rw [Nat.mul_one] at h
    exact Nat.le_trans (one_le_pow_two s) h
  have hP1 : 1 ≤ 3 ^ s * m := by
    have h : 3 ^ s * 1 ≤ 3 ^ s * m := Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1
    rw [Nat.mul_one] at h
    exact Nat.le_trans (one_le_pow_three s) h
  have hDmul : 2 * Dseg s m = 3 ^ s * m - 1 := by
    have h := Dseg_mul (s := s) (m := m) hs hm
    rw [hv] at h
    simpa using h.symm
  have hKP : 2 * (2 ^ s * m) ≤ 3 ^ s * m := by
    have hpow : 2 * 2 ^ s = 2 ^ (s + 1) := by rw [Nat.pow_succ, Nat.mul_comm]
    have h2 : 2 * (2 ^ s * m) = 2 ^ (s + 1) * m := by
      rw [← Nat.mul_assoc, hpow]
    rw [h2]
    exact Nat.mul_le_mul (pow_two_le_three (s := s) hs2) (Nat.le_refl m)
  omega

end R2
end Collatz
