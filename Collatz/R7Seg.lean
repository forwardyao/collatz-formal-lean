--
  Collatz 形式化仓库 · R7 段（自 Collatz/Basic.lean 拆出）
  ---------------------------------------------------------------
  本文件承载 R7-3 已判绿的两条定理：段内闭式 r7_Titer_seg_closed
  与末段 r7_Titer_seg_closed_end。全部基础定义与引理经 import Collatz.Basic 取得，
  本件不含任何占位符、公理声明或外部数学库依赖。构建由 lake 自动收集 Collatz/*。
--
import Collatz.Basic

namespace Collatz

/-- 段内闭式（R7-3 主件，R6 冻结稿 B 段）。
    设 `Decomp n s m`，对 `j` 归纳，范围 `j + 1 ≤ s`（段内 `j ≤ s − 1`）：
    `Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1`。
    `j < s` 时中间值 `3^j·2^(s-j)·m − 1` 为奇，套 `T_two_step` 压缩两步。
    末段 `j = s` 不进本件（交付 3 单列）。 -/
theorem r7_Titer_seg_closed
    {n s m : Nat} (hd : Decomp n s m) :
    ∀ j, j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1 := by
  intro j
  induction j with
  | zero =>
      intro _
      -- 左：Titer 0 n = n；右：3^0 · 2^s · m − 1 = 2^s · m − 1 = n（Decomp.1）
      have hm1 : n + 1 = 2 ^ s * m := hd.1
      simp [Titer, Nat.pow_zero, Nat.sub_zero, Nat.one_mul]
      rw [← hm1]
      omega
  | succ j ih =>
      intro hj
      have hj' : j + 1 ≤ s := by omega
      have hsub : 1 ≤ s - j := by omega
      -- 中间值（j 处闭式）
      have hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1 := ih hj'
      -- 中间值为奇：3^j·2^(s-j)·m 为偶（含因子 2，因 s−j ≥ 1）且 ≥ 2，减 1 为奇
      have hmid_odd : IsOdd (Titer (2 * j) n) := by
        rw [hx]
        unfold IsOdd
        have hp2 : 2 ^ (s - j) % 2 = 0 := two_pow_mod_two hsub
        have hmod : (3 ^ j * 2 ^ (s - j) * m) % 2 = 0 := by
          rw [Nat.mul_mod]
          rw [show (3 ^ j * 2 ^ (s - j)) % 2 =
                (3 ^ j % 2 * (2 ^ (s - j) % 2)) % 2 from Nat.mul_mod _ _ _]
          rw [hp2]
          simp
        have hm1 : 1 ≤ m := by
          have hodd : IsOdd m := hd.2
          unfold IsOdd at hodd
          omega
        have hge : 2 ≤ 3 ^ j * 2 ^ (s - j) * m := by
          have h2 : 2 ≤ 2 ^ (s - j) := two_le_two_pow hsub
          have h3 : 2 ^ (s - j) ≤ 3 ^ j * 2 ^ (s - j) :=
            le_mul_of_one_le_left (one_le_pow_three j)
          have h4 : 3 ^ j * 2 ^ (s - j) ≤ 3 ^ j * 2 ^ (s - j) * m :=
            le_mul_of_one_le_right hm1
          omega
        omega
      -- 两步展开：Titer (2*(j+1)) n = T (T (Titer (2*j) n))
      have hstep : Titer (2 * (j + 1)) n = T (T (Titer (2 * j) n)) := by
        show Titer (2 * j + 1 + 1) n = T (T (Titer (2 * j) n))
        rw [show 2 * j + 1 + 1 = (2 * j + 1) + 1 from by omega,
            Titer_succ, Titer_succ]
      -- 压缩 T(T x) = (3x+1)/2，再代入 x = 3^j·2^(s-j)·m − 1
      rw [hstep, T_two_step hmid_odd, hx]
      -- 核心恒等式 3·X = 2·Y：仅用 Nat.pow_succ、Nat.mul_assoc/mul_comm/mul_left_comm
      have hcore : 3 * (3 ^ j * 2 ^ (s - j) * m)
                = 2 * (3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m) := by
        have hp3 : 3 ^ (j + 1) = 3 ^ j * 3 := Nat.pow_succ 3 j
        have hp2 : 2 ^ (s - j) = 2 ^ (s - (j + 1)) * 2 := by
          rw [← Nat.pow_succ]
          congr 1
          omega
        rw [hp3, hp2]
        simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
     -- 由 3·X = 2·Y 抬到带截断减目标式。omega 不处理含 3^j/2^(s-j) 的
      -- 非线性乘积，故先 generalize 抽象为 X/Y，再套纯线性引理 key；
      -- 下界用零依赖单调性引理链经 Nat.le_trans 拼出，不经 omega 触非线性项。
      have hnum : 3 * (3 ^ j * 2 ^ (s - j) * m - 1) + 1
                  = 2 * (3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m - 1) := by
        generalize hx1 : 3 ^ j * 2 ^ (s - j) * m = X
        generalize hy1 : 3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m = Y
        have hc : 3 * X = 2 * Y := by rw [← hx1, ← hy1]; exact hcore
        have hXe : 1 ≤ X := by
          rw [← hx1]
          have hm1' : 1 ≤ m := by
            have ho := hd.2
            unfold IsOdd at ho
            omega
          have h1 : 1 ≤ 2 ^ (s - j) := one_le_pow_two (s - j)
          have h2 : 1 ≤ 2 ^ (s - j) * m :=
            Nat.le_trans h1 (le_mul_of_one_le_right hm1')
          have h3 : 1 ≤ 3 ^ j := one_le_pow_three j
          have h4 : 2 ^ (s - j) * m ≤ 3 ^ j * (2 ^ (s - j) * m) :=
            le_mul_of_one_le_left h3
          have h5 : 3 ^ j * (2 ^ (s - j) * m) = 3 ^ j * 2 ^ (s - j) * m :=
            (Nat.mul_assoc _ _ _).symm
          exact Nat.le_trans h2 (h5 ▸ h4)
        have key : ∀ a b : Nat, 3 * a = 2 * b → 1 ≤ a →
            3 * (a - 1) + 1 = 2 * (b - 1) := by
          intro a b hab ha
          omega
        exact key X Y hc hXe
      -- 除以 2 的化简：仿判绿基线 L48 实测形态，omega 直接处理 (2·Y)/2 形式
      rw [hnum]
      omega

/-- 段末段（R7-3 交付 3，v4.4）：`j = s` 单列，不并入归纳主件。
    设 `Decomp n s m`、`1 ≤ s`：`Titer (2 * s) n = 3 ^ s * m - 1`。
    起点取主件 `j = s − 1`，得 `Titer (2*(s−1)) n = 3^(s−1)·2·m − 1`；
    该值经 `s − (s−1) = 1` 化简后为奇，套 `T_two_step` 压两步；
    核心恒等式改以 `3^s = 3^(s−1)·3` 展开，末段 `2^(s−j)` 归 1。
    与归纳步的差别全在截断减法：`j = s` 时 `s − j` 归零，不能沿用中间式。 -/
theorem r7_Titer_seg_closed_end
    {n s m : Nat} (hd : Decomp n s m) (hs : 1 ≤ s) :
    Titer (2 * s) n = 3 ^ s * m - 1 := by
  -- 起点：主件取 j = s − 1
  have hprev : Titer (2 * (s - 1)) n
      = 3 ^ (s - 1) * 2 ^ (s - (s - 1)) * m - 1 :=
    r7_Titer_seg_closed hd (s - 1) (by omega)
  have hsub1 : s - (s - 1) = 1 := by omega
  -- 末段 2^(s−(s−1)) 归 1 的具体形态：直接化为 2（不经单幂引理）
  have hp1 : 2 ^ (s - (s - 1)) = 2 := by rw [hsub1]
  -- 起点值为奇：3^(s−1)·2·m 含因子 2 且 ≥ 2，减 1 为奇
  have hmid_odd : IsOdd (Titer (2 * (s - 1)) n) := by
    rw [hprev, hp1]
    unfold IsOdd
    have hmod : (3 ^ (s - 1) * 2 * m) % 2 = 0 := by
      rw [Nat.mul_mod]
      rw [show (3 ^ (s - 1) * 2) % 2
            = (3 ^ (s - 1) % 2 * (2 % 2)) % 2 from Nat.mul_mod _ _ _]
      rw [Nat.mod_self, Nat.mul_zero, Nat.zero_mod, Nat.zero_mul, Nat.zero_mod]
    have hm1 : 1 ≤ m := by
      have hodd : IsOdd m := hd.2
      unfold IsOdd at hodd
      omega
    have hge : 2 ≤ 3 ^ (s - 1) * 2 * m := by
      have h1 : 1 ≤ 3 ^ (s - 1) := one_le_pow_three (s - 1)
      have h2 : 2 ≤ 3 ^ (s - 1) * 2 := le_mul_of_one_le_left h1
      have h3 : 3 ^ (s - 1) * 2 ≤ 3 ^ (s - 1) * 2 * m :=
        le_mul_of_one_le_right hm1
      omega
    omega
  -- 两步展开：Titer (2*s) n = T (T (Titer (2*(s−1)) n))
  have hstep : Titer (2 * s) n = T (T (Titer (2 * (s - 1)) n)) := by
    have h2s : 2 * s = 2 * (s - 1) + 1 + 1 := by omega
    rw [h2s, Titer_succ, Titer_succ]
  -- 核心恒等式 3·X = 2·Y（末段以 3^s = 3^(s−1)·3 展开）
  have hcore : 3 * (3 ^ (s - 1) * 2 * m) = 2 * (3 ^ s * m) := by
    have hp3 : 3 ^ s = 3 ^ (s - 1) * 3 := by
      rw [← Nat.pow_succ]
      congr 1
      omega
    rw [hp3]
    simp only [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]
  -- 由 3·X = 2·Y 抬到带截断减目标式（抽象为 X/Y，套纯线性 key）
  have hnum : 3 * (3 ^ (s - 1) * 2 * m - 1) + 1 = 2 * (3 ^ s * m - 1) := by
    generalize hx1 : 3 ^ (s - 1) * 2 * m = X
    generalize hy1 : 3 ^ s * m = Y
    have hc : 3 * X = 2 * Y := by rw [← hx1, ← hy1]; exact hcore
    have hXe : 1 ≤ X := by
      rw [← hx1]
      have hm1 : 1 ≤ m := by
        have hodd : IsOdd m := hd.2
        unfold IsOdd at hodd
        omega
      have h1 : 1 ≤ 3 ^ (s - 1) := one_le_pow_three (s - 1)
      have h2 : 1 ≤ 3 ^ (s - 1) * 2 :=
        Nat.le_trans (show 1 ≤ 2 from by decide) (le_mul_of_one_le_left h1)
      exact Nat.le_trans h2 (le_mul_of_one_le_right hm1)
    have key : ∀ a b : Nat, 3 * a = 2 * b → 1 ≤ a →
        3 * (a - 1) + 1 = 2 * (b - 1) := by
      intro a b hab ha
      omega
    exact key X Y hc hXe
  rw [hstep, T_two_step hmid_odd, hprev, hp1, hnum]
  -- 除以 2 的化简：末段 (2·(3^s·m − 1)) / 2 = 3^s·m − 1
  have hfin : (2 * (3 ^ s * m - 1)) / 2 = 3 ^ s * m - 1 := by
    generalize hy2 : 3 ^ s * m = Y
    omega
  exact hfin
end Collatz
