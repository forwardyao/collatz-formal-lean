/-
  Collatz 形式化线 · M2 下降特例（靶点 s = 3, m ≡ 3 [mod 16]）
  ------------------------------------------------------------------
  依赖边界：仅复用 Collatz.Basic 在册的 T / Titer / v2 / IsOdd /
  Decomp / vseg / Dseg，与 Collatz.Arith、Collatz.R2Seg、
  Collatz.R7Seg 在册引理。本件只新增 theorem，不新增任何 def。
  口径纯净：import Init + 本仓自建库，零外部大库。
  条件式定理，只称「在前提下成立」，不把前提当已证。
  ------------------------------------------------------------------
-/
import Init
import Collatz.Arith
import Collatz.Basic
import Collatz.R2Seg
import Collatz.R7Seg

namespace Collatz

/-! ### 辅助引理（只服务于本件合成，不引入新定义） -/

/-- `Titer` 的加法合成：先做 `a` 步、再做 `b` 步。
    对 `b` 归纳（对 `a` 归纳会多出「`T` 与迭代交换」的额外负担）。 -/
theorem Titer_add (a b n : Nat) :
    Titer (a + b) n = Titer b (Titer a n) := by
  induction b with
  | zero => rw [Nat.add_zero]; rfl
  | succ k ih =>
      rw [Nat.add_succ, Titer_succ, ih, Titer_succ]

/-- 段内连续减半：`Titer k (2 ^ k * d) = d`。
    每步 `T` 命中偶数分支除以 2，`k` 步后正好剥掉 `k` 个因子 2。
    量词必须写成 `∀ k d` 并对 `k` 归纳，`d` 留在归纳假设内；
    若先 `intro d` 再归纳，归纳式锁不住 `2 * d` 这一实例。 -/
theorem Titer_pow_two_mul :
    ∀ (k d : Nat), Titer k (2 ^ k * d) = d := by
  intro k
  induction k with
  | zero =>
      intro d
      rw [Nat.pow_zero, Nat.one_mul]; rfl
  | succ k ih =>
      intro d
      have hexp : 2 ^ (k + 1) * d = 2 ^ k * (2 * d) := by
        rw [Nat.pow_succ, Nat.mul_assoc]
      rw [hexp, Titer_succ, ih]
      have heven : (2 * d) % 2 = 0 := by omega
      have hT : T (2 * d) = d := by
        unfold T
        rw [ite_eq_left heven]
        exact Nat.mul_div_cancel_left d (by omega : 0 < 2)
      rw [hT]

/-- 右乘保序（只用 `Nat.succ_mul` / `Nat.zero_mul`，
    不依赖 Core 中签名易变的 `Nat.mul_le_mul_left`）。 -/
theorem nat_mul_le_mul_left {t a b : Nat} (hab : a ≤ b) :
    t * a ≤ t * b := by
  induction t with
  | zero => rw [Nat.zero_mul, Nat.zero_mul]; omega
  | succ k ih =>
      rw [Nat.succ_mul, Nat.succ_mul]
      omega

/-- `2` 的幂对指数单调（用 `Nat.pow_add` ＋在册 `one_le_pow_two`，
    不依赖 Mathlib 的 `Nat.pow_le_pow_of_le_right`）。 -/
theorem pow_two_le_pow_two {a b : Nat} (hab : a ≤ b) :
    2 ^ a ≤ 2 ^ b := by
  obtain ⟨c, rfl⟩ : ∃ c, b = a + c := ⟨b - a, by omega⟩
  rw [Nat.pow_add]
  have h1 : 1 ≤ 2 ^ c := one_le_pow_two c
  have h := nat_mul_le_mul_left (t := 2 ^ a) h1
  rw [Nat.mul_one] at h
  exact h

/-- 乘 2 使 `v2` 加一（正数情形，由在册 `v2_two_mul_succ` 换壳）。 -/
theorem v2_two_mul {u : Nat} (hu : 1 ≤ u) :
    v2 (2 * u) = v2 u + 1 := by
  cases u with
  | zero => omega
  | succ k => exact v2_two_mul_succ k

/-- `v2 (2 ^ k * q) = k + v2 q`（`q` 为正）。 -/
theorem v2_pow_two_mul {k q : Nat} (hq : 1 ≤ q) :
    v2 (2 ^ k * q) = k + v2 q := by
  induction k with
  | zero => rw [Nat.pow_zero, Nat.one_mul, Nat.zero_add]
  | succ k ih =>
      have h1 : 1 ≤ 2 ^ k := one_le_pow_two k
      have hp : 1 ≤ 2 ^ k * q := by
        have h := nat_mul_le_mul_left (t := 2 ^ k) hq
        rw [Nat.mul_one] at h
        exact Nat.le_trans h1 h
      have hexp : 2 ^ (k + 1) * q = 2 * (2 ^ k * q) := by
        rw [Nat.pow_succ, Nat.mul_comm (2 ^ k) 2, Nat.mul_assoc]
      rw [hexp, v2_two_mul hp, ih]
      exact Nat.add_right_comm k (v2 q) 1

/-! ### 靶点上的 vseg 下界 -/

/-- 设 `m % 16 = 3`，则 `4 ≤ vseg 3 m`。
    走机械路径：`m = 16 q + 3` 代入得 `3 ^ 3 * m - 1 = 16 * (27 q + 5)`，
    直接写出 16 的因子，避开模运算引理。 -/
theorem m2_vseg_ge_four {m : Nat} (hm16 : m % 16 = 3) :
    4 ≤ vseg 3 m := by
  show 4 ≤ v2 (3 ^ 3 * m - 1)
  obtain ⟨q, hq⟩ : ∃ q, m = 16 * q + 3 := ⟨m / 16, by omega⟩
  have hcalc : 3 ^ 3 * (16 * q + 3) - 1 = 16 * (27 * q + 5) := by
    have p3 : (3 : Nat) ^ 3 = 27 := by decide
    rw [p3]; omega
  have hq1 : 1 ≤ 27 * q + 5 := by omega
  rw [hq, hcalc, show (16 : Nat) = 2 ^ 4 from rfl,
      v2_pow_two_mul hq1]
  exact Nat.le_add_right 4 (v2 (27 * q + 5))

/-! ### M2 主件（陈述已冻结，先立后证） -/

/-- **M2 下降特例（靶点 s = 3, m ≡ 3 [mod 16]，等价 n ≡ 23 [mod 128]）**
    设 `Decomp n 3 m` 且 `m % 16 = 3`，则
    `Titer (2 * 3 + vseg 3 m) n < n`。

    路线：`r7_Titer_seg_closed_end` 取段末值 → `R2.Dseg_mul` 分解出
    `2 ^ vseg 3 m * Dseg 3 m` → `Titer_pow_two_mul` 连除落至
    `Dseg 3 m` → `Titer_add` 合成完整周期 → `R2.seg_descend_iff`
    把下降化为 `m * (2 ^ (3 + v) - 27) > 2 ^ v - 1`；
    该不等式由 `v ≥ 4`（左 `≥ 101 m`）与 `2 ^ v ≤ 27 * m - 1`
    （右 `≤ 27 m - 2`）夹住，与 `v` 的具体值无关。 -/
theorem m2_descend_s3
    {n m : Nat} (hd : Decomp n 3 m) (hm16 : m % 16 = 3) :
    Titer (2 * 3 + vseg 3 m) n < n := by
  have hs : 1 ≤ (3 : Nat) := by omega
  have hm : IsOdd m := hd.2
  have hv : 4 ≤ vseg 3 m := m2_vseg_ge_four hm16
  have hm3 : 3 ≤ m := by omega
  -- 幂常量显式落地，便于 omega 把 27 / 8 当数处理
  have p3 : (3 : Nat) ^ 3 = 27 := by decide
  have p8 : (2 : Nat) ^ 3 = 8 := by decide
  -- Decomp 给出 n + 1 = 2^3 * m，先把 2^3 落成 8 再交给 omega
  have hdn : n + 1 = 8 * m := by
    have h := hd.1
    rw [show ((2 : Nat) ^ 3) = 8 from rfl] at h
    exact h
  have hn : n = 8 * m - 1 := by omega
  -- 段末值（在册 R7 末段件）
  have h2s : Titer (2 * 3) n = 27 * m - 1 := by
    rw [← p3]; exact r7_Titer_seg_closed_end hd hs
  -- 段末值分解为 2^v · Dseg（在册，内层 namespace R2）
  have hmul : 27 * m - 1 = 2 ^ vseg 3 m * Dseg 3 m := by
    rw [← p3]; exact R2.Dseg_mul hs hm
  -- 奇部至少为 1（由 hmul 反推，不引 Dseg_odd）
  have hpos : 1 ≤ 27 * m - 1 := by omega
  have hD1 : 1 ≤ Dseg 3 m := by
    rcases Nat.eq_zero_or_pos (Dseg 3 m) with hz | hpz
    · rw [hz, Nat.mul_zero] at hmul; omega
    · exact hpz
  -- 再经 vseg 次连除落到奇部
  have hdown :
      Titer (vseg 3 m) (27 * m - 1) = Dseg 3 m := by
    rw [hmul, Titer_pow_two_mul]
  -- 合成完整周期
  have hfull : Titer (2 * 3 + vseg 3 m) n = Dseg 3 m := by
    rw [Titer_add, h2s, hdown]
  -- 判据左端：2^(3+v) ≥ 128，故 2^(3+v) − 27 ≥ 101
  have hge7 : 128 ≤ 2 ^ (3 + vseg 3 m) :=
    Nat.le_trans (show 128 ≤ 2 ^ 7 from by decide)
      (pow_two_le_pow_two (by omega : 7 ≤ 3 + vseg 3 m))
  have hkey : 2 ^ (3 + vseg 3 m) - 27 ≥ 101 :=
    Nat.sub_le_sub_right hge7 27
  have hlhs : 101 * m ≤ m * (2 ^ (3 + vseg 3 m) - 27) := by
    rw [Nat.mul_comm 101 m]
    exact nat_mul_le_mul_left (t := m) hkey
  -- 判据右端：2^v − 1 ≤ 27 m − 2 < 101 m
  have h2v : 2 ^ vseg 3 m ≤ 27 * m - 1 := by
    have h := nat_mul_le_mul_left (t := 2 ^ vseg 3 m) hD1
    rw [Nat.mul_one, ← hmul] at h; exact h
  have hlt2 : 2 ^ vseg 3 m - 1 < 101 * m := by omega
  -- 两端用传递性夹住：此处目标含 m · (非常量)，不能交给 omega
  have hgoal :
      m * (2 ^ (3 + vseg 3 m) - 27) > 2 ^ vseg 3 m - 1 :=
    Nat.lt_of_lt_of_le hlt2 hlhs
  -- 换回 3^3 形态以消费在册判据
  have hgoal' :
      m * (2 ^ (3 + vseg 3 m) - 3 ^ 3) > 2 ^ vseg 3 m - 1 := by
    rw [p3]; exact hgoal
  have hlt : Dseg 3 m < 8 * m - 1 := by
    rw [← p8]
    exact (R2.seg_descend_iff hs hm).mpr hgoal'
  rw [hfull, hn]
  exact hlt

end Collatz
