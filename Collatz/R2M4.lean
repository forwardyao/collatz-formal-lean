/-
  Collatz 形式化线 · M4 受限下降引理（靶类 s = 3, m ≡ 3 [mod 16]）
  ------------------------------------------------------------------
  依赖边界：仅复用 Collatz.Basic 在册的 Titer / Decomp / vseg，
  与 Collatz.R2M2 在册的 m2_descend_s3。本件新增一个 def（靶类谓词
  Tgt3）与两个 theorem，不重证任何已在册定理。
  口径纯净：import Init + 本仓自建库，零外部大库。
  条件式定理，只称「在前提下成立」，不把前提当已证；
  本件不含归纳闭合，不宣称达 1。
  ------------------------------------------------------------------
-/
import Init
import Collatz.Basic
import Collatz.R2M2

namespace Collatz

/-- 靶类：某段分解的奇部分落在 `3 [mod 16]` 上。 -/
def Tgt3 (n : Nat) : Prop := ∃ m, Decomp n 3 m ∧ m % 16 = 3

/-- `Tgt3` 的消除入口：由靶类成员资格取出分解见证。 -/
theorem tgt3E {n : Nat} (h : Tgt3 n) :
    ∃ m, Decomp n 3 m ∧ m % 16 = 3 := h

/-- **M4 受限下降引理（接口件）**：靶类成员经一段映射严格下降。
    内容是 M2 主定理 `m2_descend_s3` 在靶类谓词上的实例化，不新增数学内容；
    价值只在给后续闭合步一个可复用的入口谓词。
    不含归纳闭合，不宣称达 1。 -/
theorem m4_descend_tgt3 {n m : Nat}
    (hd : Decomp n 3 m) (hm16 : m % 16 = 3) :
    Titer (2 * 3 + vseg 3 m) n < n :=
  m2_descend_s3 hd hm16

end Collatz
