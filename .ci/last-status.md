# lean-build 回执（自动回写）

- commit: ba27208063c14c4814b25ddc0a77d6ac70c3b415
- run_id: 50259672467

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
5:error: Collatz/Basic.lean:473:40: Tactic `rewrite` failed: Did not find an occurrence of the pattern
20:error: Collatz/Basic.lean:513:14: Tactic `rewrite` failed: Did not find an occurrence of the pattern
44:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/Basic.lean:473:40: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  2 ^ (s - j) % 2
in the target expression
  3 ^ j * 2 ^ (s - j) % 2 % 2 * (m % 2 % 2) % 2 = 0

n s m : Nat
hd : Decomp n s m
j : Nat
ih : j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hj : j + 1 + 1 ≤ s
hj' : j + 1 ≤ s
hsub : 1 ≤ s - j
hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hp2 : 2 ^ (s - j) % 2 = 0
⊢ 3 ^ j * 2 ^ (s - j) % 2 % 2 * (m % 2 % 2) % 2 = 0
error: Collatz/Basic.lean:513:14: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  3 ^ j * 2 ^ (s - j) * m
in the target expression
  1 ≤ X

n s m : Nat
hd : Decomp n s m
j : Nat
ih : j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hj : j + 1 + 1 ≤ s
hj' : j + 1 ≤ s
hsub : 1 ≤ s - j
hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hmid_odd : IsOdd (Titer (2 * j) n)
hstep : Titer (2 * (j + 1)) n = T (T (Titer (2 * j) n))
hcore : 3 * (3 ^ j * 2 ^ (s - j) * m) = 2 * (3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m)
X : Nat
hx1 : 3 ^ j * 2 ^ (s - j) * m = X
Y : Nat
hy1 : 3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m = Y
hc : 3 * X = 2 * Y
⊢ 1 ≤ X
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
