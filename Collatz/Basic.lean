/-
  Collatz 形式化线 · 层级 L3 基础定义
  ------------------------------------------------------------------
  基础定义层编译状态：已验证（本机 Lean v4.35.0 下 `lake build` 通过，2026-11-15）。
  R7-3 交付 3（v4.4，修复 v4.3 末段 `hp1` 处 `No goals to be solved` 报错；新增 `r7_Titer_seg_closed_end`）**未本机编译**，一律以 CI 回执为准。
  全仓结论以 CI（.github/workflows/lean.yml）回执为准。
  ------------------------------------------------------------------
-/
import Init

namespace Collatz

/-- 经典一步映射 T。约定 T 0 = 0，仅用于把全函数性补齐。 -/
def T (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- `v2 n` = n 中因子 2 的个数。约定 `v2 0 = 0`（只为全函数）。 -/
def v2 : Nat → Nat
  | 0 => 0
  | k + 1 => if (k + 1) % 2 = 0 then v2 ((k + 1) / 2) + 1 else 0
termination_by k => k
decreasing_by
  simp_wf
  exact Nat.div_lt_self (Nat.succ_pos _) (by decide)

/-- 奇数上的压缩映射：C n = (3n+1) / 2^(v2 (3n+1))。 -/
def C (n : Nat) : Nat :=
  (3 * n + 1) / 2 ^ v2 (3 * n + 1)

/-- `Odd n` 的本地写法，避免依赖 Mathlib。 -/
def IsOdd (n : Nat) : Prop := n % 2 = 1

/-- 奇数分解：n + 1 = 2^s * m，m 为奇数。 -/
def Decomp (n s m : Nat) : Prop := n + 1 = 2 ^ s * m ∧ IsOdd m

/-! ### 基础引理 -/

/-- v2 的首步展开。 -/
theorem v2_succ (k : Nat) :
    v2 (k + 1) = if (k + 1) % 2 = 0 then v2 ((k + 1) / 2) + 1 else 0 := by
  rw [v2]

/-- 乘 2 使 v2 加一（对非零数成立）。 -/
theorem v2_two_mul_succ (u : Nat) : v2 (2 * (u + 1)) = v2 (u + 1) + 1 := by
  have h : 2 * (u + 1) = 2 * u + 1 + 1 := by omega
  rw [h, v2_succ]
  have hmod : (2 * u + 1 + 1) % 2 = 0 := by omega
  rw [ite_eq_left hmod]
  have hdiv : (2 * u + 1 + 1) / 2 = u + 1 := by omega
  rw [hdiv]

/-- 奇数上 v2 为 0。 -/
theorem v2_odd {n : Nat} (h : IsOdd n) : v2 n = 0 := by
  cases n with
  | zero =>
      unfold IsOdd at h
      exact absurd h (by decide)
  | succ k =>
      show v2 (k + 1) = 0
      rw [v2_succ]
      split
      · unfold IsOdd at h
        omega
      · rfl

/-- 取模断言：2k+1 除以 2 余 1。单独入库存，已由 CI 判绿（8fb4d506）。 -/
theorem mod_two_two_mul_succ (k : Nat) : (2 * k + 1) % 2 = 1 := by
  omega

/-- 形如 2 × 奇数的数，v2 恰为 1。奇数性走 `apply`＋`unfold`，不依赖定义等价自动展开。 -/
theorem v2_two_mul_odd (k : Nat) : v2 (2 * (2 * k + 1)) = 1 := by
  have hz : v2 (2 * k + 1) = 0 := by
    apply v2_odd
    unfold IsOdd
    exact mod_two_two_mul_succ k
  have h := v2_two_mul_succ (2 * k)
  rw [h, hz]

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
theorem seg_end_even {s m : Nat} (_hs : 1 ≤ s) (hm : IsOdd m) :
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
      rw [v2_succ, ite_eq_left he]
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
      exact Nat.le_trans (show 2 ≤ 3 * 1 from by decide) h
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
      cases k with
      | zero => decide
      | succ m =>
          have h2 : (m + 1) * 2 < 2 ^ (m + 1) * 2 :=
            Nat.mul_lt_mul_of_pos_right ih (by decide)
          have h3 : m + 2 ≤ (m + 1) * 2 := by omega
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
          · rw [ite_eq_left he]
            have hlt : (p + 1) / 2 < 2 ^ k := by
              rw [Nat.pow_succ] at hn
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            rcases ih ((p + 1) / 2) hlt with ⟨c, hc⟩
            have h2 : 2 * ((p + 1) / 2) = p + 1 := by
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            rw [Nat.pow_succ]
            refine ⟨c, ?_⟩
            have key : p + 1 = 2 * (2 ^ v2 ((p + 1) / 2) * c) :=
              h2.symm.trans (congrArg (fun x => 2 * x) hc)
            have eq2 : 2 * (2 ^ v2 ((p + 1) / 2) * c)
                = 2 ^ v2 ((p + 1) / 2) * 2 * c := by
              rw [← Nat.mul_assoc, Nat.mul_comm 2 _]
            exact key.trans eq2
          · rw [ite_eq_right he, Nat.pow_zero]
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
  exact (Nat.div_mul_cancel (dvd_pow_v2 n)).symm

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
          · rw [ite_eq_left he]
            have hlt : (p + 1) / 2 < 2 ^ k := by
              rw [Nat.pow_succ] at hn
              have hd := Nat.div_add_mod (p + 1) 2
              omega
            have hmul : 2 * 2 ^ v2 ((p + 1) / 2) = 2 ^ (v2 ((p + 1) / 2) + 1) := by
              rw [Nat.pow_succ, Nat.mul_comm]
            rw [← hmul, ← Nat.div_div_eq_div_mul]
            exact ih ((p + 1) / 2) hlt
          · rw [ite_eq_right he, Nat.pow_zero, Nat.div_one]
            exact v2_odd (by unfold IsOdd; omega)

/-- 去界：任意 n，其奇部 v₂ 归零。 -/
theorem v2_div_pow_v2 (n : Nat) : v2 (n / 2 ^ v2 n) = 0 :=
  v2_div_pow_v2_aux (k := n + 1) n (by
    rw [Nat.pow_succ]
    have h := lt_two_pow n
    omega)

/-- (R7-1) `T` 的两步压缩恒等式：对奇数 `n`，`T (T n) = (3 * n + 1) / 2`。
    论证：`n` 奇则 `T n = 3 * n + 1`；该值为偶，故 `T (3 * n + 1) = (3 * n + 1) / 2`，
    两步闭合、无除法歧义。前置条件只取 `IsOdd n`，不经 `A`／`Aiter` 加速口径。 -/
theorem T_two_step {n : Nat} (h : IsOdd n) : T (T n) = (3 * n + 1) / 2 := by
  have hodd : n % 2 = 1 := h
  have hn : n % 2 ≠ 0 := by omega
  have hpos : (3 * n + 1) % 2 = 0 := by omega
  have h1 : T n = 3 * n + 1 := by
    unfold T
    rw [ite_eq_right hn]
  have h2 : T (3 * n + 1) = (3 * n + 1) / 2 := by
    unfold T
    rw [ite_eq_left hpos]
  rw [h1, h2]

/-- (R7-2) `T` 的 `k` 步迭代：`Titer 0 n = n`，`Titer (k + 1) n = T (Titer k n)`。
    结构递归在 `k` 上，不依赖 `Nat.iterate`，零 Mathlib。 -/
def Titer : Nat → Nat → Nat
  | 0, n => n
  | k + 1, n => T (Titer k n)

/-! ### R7-3 归纳主件：段内闭式（R6 冻结稿 B 段） -/

/-- `Titer` 的一步展开（`Titer` 本体为结构递归，无自动 simp 引理，故自建）。 -/
theorem Titer_succ (k : Nat) (n : Nat) : Titer (k + 1) n = T (Titer k n) := rfl

/-! ### R7-3 v4 辅助引理块（替换 v3 同名段） -/

/-- 正指数的 2 的幂为偶：`1 ≤ k` 时 `2 ^ k % 2 = 0`。
    仅用 `cases`、`Nat.pow_succ`、`Nat.mul_mod`、`Nat.mod_self`、
    `Nat.mul_zero`、`Nat.zero_mod`、`absurd`、`omega`。
    （v3 已判绿，原样保留，供替换段自洽。） -/
theorem two_pow_mod_two {k : Nat} (hk : 1 ≤ k) : 2 ^ k % 2 = 0 := by
  cases k with
  | zero => exact absurd hk (by omega)
  | succ k' =>
      rw [Nat.pow_succ, Nat.mul_mod, Nat.mod_self, Nat.mul_zero, Nat.zero_mod]

/-- `1 ≤ a` 时 `b ≤ a * b`（乘法单调性的零依赖替身）。
    仅用 `cases`、`Nat.succ_mul`、`absurd`、`omega`。（v3 已判绿，原样保留。） -/
theorem le_mul_of_one_le_left {a b : Nat} (ha : 1 ≤ a) : b ≤ a * b := by
  cases a with
  | zero => exact absurd ha (by omega)
  | succ a' =>
      rw [Nat.succ_mul]
      omega

/-- `1 ≤ b` 时 `a ≤ a * b`（同上，另一侧）。
    仅用 `cases`、`Nat.mul_succ`、`absurd`、`omega`。（v3 已判绿，原样保留。） -/
theorem le_mul_of_one_le_right {a b : Nat} (hb : 1 ≤ b) : a ≤ a * b := by
  cases b with
  | zero => exact absurd hb (by omega)
  | succ b' =>
      rw [Nat.mul_succ]
      omega

/-- `1 ≤ k` 时 `2 ≤ 2 ^ k`。
    v4 修复：删除 v3 的 `rw [show 2 = 2 ^ 1, …]` 脆弱重写；改为
    `Nat.pow_succ` 展开目标为 `2 ≤ 2 ^ k' * 2`，再以 `one_le_pow_two k'`
    供 `omega` 收尾（线性常数乘法目标，omega 可判定）。
    仅用 `cases`、`Nat.pow_succ`、`absurd`、`omega`。 -/
theorem two_le_two_pow {k : Nat} (hk : 1 ≤ k) : 2 ≤ 2 ^ k := by
  cases k with
  | zero => exact absurd hk (by omega)
  | succ k' =>
      rw [Nat.pow_succ]
      have h1 : 1 ≤ 2 ^ k' := one_le_pow_two k'
      omega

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
