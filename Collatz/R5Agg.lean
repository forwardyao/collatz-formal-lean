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

/-! ### R5 续件：断言 1b / 3 / D1

本段只新增，不回改上文。三项对应 R5 断言表 1b、3、D1。
按 C 分层口径，断言 1、2、2b 已由 `Collatz.R2` 覆盖（`seg_descend_iff`、
`Dseg_mul`、`Dseg_odd`），断言 4 由 `vseg_eq_one_iff` 覆盖，均不在此重写。
本段只用 Lean 4 core 与本仓 Basic/R5Agg 已有引理，不含 sorry。
-/

/-- 断言 1b：`vseg s m = 0` 时，(A) 右端常数项 `2^v − 1` 归零，
    故 (A) 右端化为 `m * (2^s − 3^s) > 0`。只替换常数项，不改 (A) 的陈述。 -/
theorem r5b_rhs_vseg_zero {s m : Nat} (h : vseg s m = 0) :
    (m * (2 ^ (s + vseg s m) - 3 ^ s) > 2 ^ vseg s m - 1) ↔
      m * (2 ^ (s + vseg s m) - 3 ^ s) > 0 := by
  rw [h, Nat.add_zero, Nat.pow_zero]
  constructor <;> intro hh <;> omega

/-- 断言 3 的整数判据：(D) 中 `k₀ = ⌊s·log₂(3/2)⌋ + 1` 的无对数替代。
    此处只给判据本身，不宣称对一切 s 有闭式解。 -/
def r5_kcrit (s k : Nat) : Prop := 3 ^ s < 2 ^ (s + k)

/-- 断言 3（其一）：判据在 `k` 上单调——一旦成立，更大的 `k` 仍成立。 -/
theorem r5b_kcrit_mono {s k k' : Nat} (h : r5_kcrit s k) (hk : k ≤ k') :
    r5_kcrit s k' := by
  unfold r5_kcrit at *
  have hsplit : 2 ^ (s + k') = 2 ^ (s + k) * 2 ^ (k' - k) := by
    rw [← Nat.pow_add]
    congr 1
    omega
  rw [hsplit]
  refine Nat.lt_of_lt_of_le h ?_
  have hb : 1 ≤ 2 ^ (k' - k) := one_le_pow_two (k' - k)
  have hmul : 2 ^ (s + k) * 1 ≤ 2 ^ (s + k) * 2 ^ (k' - k) :=
    Nat.mul_le_mul (Nat.le_refl (2 ^ (s + k))) hb
  simpa using hmul

/-- 断言 3（其二）：判据成立且 `k ≤ vseg s m` 时，`2^(s+v) > 3^s`，
    即 (A) 的系数 `2^(s+v) − 3^s` 为正（等价于 `1 ≤ 2^(s+v) − 3^s`）。 -/
theorem r5b_coeff_pos {s k v : Nat} (h : r5_kcrit s k) (hkv : k ≤ v) :
    3 ^ s < 2 ^ (s + v) := by
  unfold r5_kcrit at h
  have hsplit : 2 ^ (s + v) = 2 ^ (s + k) * 2 ^ (v - k) := by
    rw [← Nat.pow_add]
    congr 1
    omega
  have hle : 2 ^ (s + k) ≤ 2 ^ (s + v) := by
    rw [hsplit]
    have hb : 1 ≤ 2 ^ (v - k) := one_le_pow_two (v - k)
    have hmul : 2 ^ (s + k) * 1 ≤ 2 ^ (s + k) * 2 ^ (v - k) :=
      Nat.mul_le_mul (Nat.le_refl (2 ^ (s + k))) hb
    simpa using hmul
  exact Nat.lt_of_lt_of_le h hle

/-- 断言 D1（定义层）：文本层 `A(x) = (3x+1)/2` 只对奇数 `x` 成立；
    本仓 `T` 是全函数（约定 `T 0 = 0`），奇数上 `T x = 3x+1`。
    只补说明引理，不动任何既有定义与陈述。 -/
theorem r5b_T_of_isOdd {x : Nat} (hx : IsOdd x) : T x = 3 * x + 1 := by
  unfold T
  have hx' : x % 2 = 1 := hx
  have h : x % 2 ≠ 0 := by omega
  rw [if_neg h]

end Collatz
