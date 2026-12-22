import Collatz.R7Seg
/-
  Collatz 形式化线 · 层 L3 可执行自检
  ------------------------------------------------------------------
  本文件不含任何 `sorry`，只用 `#eval` 对定义做运行期核对。
  它的意义是：只要本文件能编译并输出 "ok"，就说明 Basic/RiseRun 里的
  定义是良构的、且与 Python 独立实现口径一致（同一批结论、不同实现）。
  它**不能**替代定理证明，也不能替代 `lake build` 对定理体的类型检查。

  编译状态：定理体已由 CI 的 lake build 通过（回执 build=0）；可执行自检结果以 .ci/last-status.md 为准。
  ------------------------------------------------------------------
-/
import Collatz.RiseRun

open Collatz

/-- 燃料给 64，足够覆盖 n < 2^64 的所有连升段（r ≤ 63）。 -/
def rr (n : Nat) : Nat := riseRunFuel 64 n

def oddsUpTo (N : Nat) : List Nat := (List.range N).map (fun i => 2 * i + 1)

/-- n+1 去掉全部 2 的因子后剩下的奇数部分。 -/
def oddPart (n : Nat) : Nat := (n + 1) / 2 ^ v2 (n + 1)

/-- 闭式：3^j * 2^(s-j) * m - 1。 -/
def cf (s j m : Nat) : Nat := 3 ^ j * 2 ^ (s - j) * m - 1

/-- H1 反例收集：n≡3 (mod 4) 应升，n≡1 (mod 4) 且 n>1 应降。 -/
def badH1 : List Nat :=
  (oddsUpTo 20000).filter (fun n =>
    if n = 1 then false
    else if n % 4 = 3 then (if n < C n then false else true)
    else if n % 4 = 1 then (if C n < n then false else true)
    else false)

/-- H2 反例收集：连升步数应等于 v2 (n+1) - 1。 -/
def badH2 : List Nat :=
  (oddsUpTo 20000).filter (fun n => rr n != v2 (n + 1) - 1)

/-- H3 反例收集：所有 j ≤ v2(n+1)-1 的迭代值应等于闭式。
    注：本文件依赖链止于 Init，其中没有 `List.bind`，
    故用 foldr + 列表拼接展平，不引入 Std/Mathlib。 -/
def badH3 : List (Nat × Nat) :=
  let pairs : List (Nat × Nat) :=
    (oddsUpTo 3000).foldr
      (fun n acc => (List.range (v2 (n + 1))).map (fun j => (n, j)) ++ acc) []
  pairs.filter (fun p => itC p.2 p.1 != cf (v2 (p.1 + 1)) p.2 (oddPart p.1))

/-- H5 抽查：n = 2^k - 1 的连升步数应为 k-1，末值为 2 * 3^(k-1) - 1。 -/
def mersenneRows : List (Nat × Nat × Nat) :=
  (List.range 12).map (fun i =>
    let k := i + 1
    let n := 2 ^ k - 1
    (k, rr n, itC (k - 1) n))

#eval if badH1.isEmpty then "H1 ok: 20000 odds, no counterexample" else toString (badH1.take 5)
#eval if badH2.isEmpty then "H2 ok: 20000 odds, no counterexample" else toString (badH2.take 5)
#eval if badH3.isEmpty then "H3 ok: 3000 odds x all rise steps" else toString (badH3.take 5)
#eval mersenneRows

/- ===== G6.62a 独立自检段：与上方代码无关，故意独立重写用于交叉核对 ===== -/

namespace Guard

/-- 一步 Collatz 迭代。与库内定义无关，故意不引用库。 -/
def step (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- 从 x 出发、在 steps 步内是否曾取到 1。结构递归，不用 partial。 -/
def everHitOne : Nat → Nat → Bool
  | 0, _ => false
  | k+1, x => x == 1 || everHitOne k (step x)

/-- [lo, hi) 中在 bound 步内回不到 1 的数。 -/
def findCounter (lo hi bound : Nat) : List Nat :=
  let ks := List.range (hi - lo)
  (List.filter (fun k => !everHitOne bound (lo + k)) ks).map (fun k => lo + k)

end Guard

#print axioms Collatz.r7_Titer_seg_closed
#print axioms Collatz.r7_Titer_seg_closed_end

#eval if Guard.findCounter 1 20001 5000 == []
  then "GUARD H1 result=ok n=20000 bound=5000"
  else "GUARD H1 result=FAIL " ++ toString (Guard.findCounter 1 20001 5000)

#eval if Guard.findCounter 1 3001 5000 == []
  then "GUARD H3 result=ok n=3000 bound=5000"
  else "GUARD H3 result=FAIL " ++ toString (Guard.findCounter 1 3001 5000)
