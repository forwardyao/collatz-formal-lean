import Collatz.Basic

/-!
# R5Agg：R5 断言 P 及其私有引理

本文件为 R5 阶段新增文件，`Collatz/Basic.lean` 一行不动（MD5 锁定 `aa6b7939…`）。
H0/H1/G1/G2 与断言 P 全部作为本文件私有引理，名称统一加 `r5_` 前缀防撞名。
归属依据：R5_P_断言_v2.md §六 方案 (b)。
-/

namespace Collatz

-- 管道哨兵（仅第 1 步）：构建日志出现下面这行文本＝本文件确被编译。
-- 第 1 步判绿后于第 2 步删除，删除动作单独提交，便于回看。
# eval "R5AGG-PIPELINE-ALIVE-01"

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

end Collatz
