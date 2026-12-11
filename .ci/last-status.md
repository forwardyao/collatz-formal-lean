# lean-build 回执（自动回写）

- commit: 69d24692d5f89bcbb472608f4da0cbca326469fb
- run_id: 48717418238

## 版本锚点
~~~
Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)
Lean (version 4.35.0, x86_64-unknown-linux-gnu, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)
~~~
## 退出码（0 为通过）
~~~
exit=1
exit=1
~~~
## olean 产物清单
~~~
~~~
## build.log 中的 error 行（最多 30 条）
~~~
23:error: Collatz/Basic.lean:230:6: Type mismatch: After simplification, term
29:error: Collatz/Basic.lean:277:36: omega could not prove the goal:
39:error: Collatz/Basic.lean:306:29: Tactic `rewrite` failed: Did not find an occurrence of the pattern
58:error: Collatz/Basic.lean:320:2: Type mismatch
74:error: build failed
~~~
## build.log 尾部 40 行
~~~
warning: Collatz/Basic.lean:296:16: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
error: Collatz/Basic.lean:306:29: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?n * (?m * ?k)
in the target expression
  p + 1 = 2 ^ v2 ((p + 1) / 2) * 2 * c

k : Nat
ih : ∀ (n : Nat), n < 2 ^ k → 2 ^ v2 n ∣ n
p : Nat
hn : p + 1 < 2 ^ (k + 1)
he : (p + 1) % 2 = 0
hlt : (p + 1) / 2 < 2 ^ k
c : Nat
hc : (p + 1) / 2 = 2 ^ v2 ((p + 1) / 2) * c
h2 : 2 * ((p + 1) / 2) = p + 1
⊢ p + 1 = 2 ^ v2 ((p + 1) / 2) * 2 * c
warning: Collatz/Basic.lean:307:16: `if_neg` has been deprecated: Use `ite_eq_right` instead

Hint: Replace the deprecated name:
  i̵f̵_̵n̵e̵g̵i̲t̲e̲_̲e̲q̲_̲r̲i̲g̲h̲t̲
error: Collatz/Basic.lean:320:2: Type mismatch
  Nat.div_mul_cancel (dvd_pow_v2 n)
has type
  n / 2 ^ v2 n * 2 ^ v2 n = n
but is expected to have type
  n = n / 2 ^ v2 n * 2 ^ v2 n
warning: Collatz/Basic.lean:346:16: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
warning: Collatz/Basic.lean:355:16: `if_neg` has been deprecated: Use `ite_eq_right` instead

Hint: Replace the deprecated name:
  i̵f̵_̵n̵e̵g̵i̲t̲e̲_̲e̲q̲_̲r̲i̲g̲h̲t̲
Some required targets logged failures:
- Collatz.Basic
error: build failed
~~~
## test.log 中的 error 行（最多 30 条）
~~~
1:Collatz/Test.lean:12:0: error: object file '/home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/RiseRun.olean' of module Collatz.RiseRun does not exist
~~~
## test.log 尾部 60 行
~~~
Collatz/Test.lean:12:0: error: object file '/home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/RiseRun.olean' of module Collatz.RiseRun does not exist
~~~
## sorry 清单（应 7 处）
~~~
~~~
