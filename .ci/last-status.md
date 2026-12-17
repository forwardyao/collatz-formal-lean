# lean-build 回执（自动回写）

- commit: b5e5aba5dfb930e6b0714a0d8f492c47ead6ccbd
- run_id: 50014368873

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
5:error: Collatz/Basic.lean:410:3: unknown tactic
6:error: Collatz/Basic.lean:409:61: unsolved goals
10:error: Collatz/Basic.lean:460:11: unknown tactic
11:error: Collatz/Basic.lean:450:57: unsolved goals
22:error: Collatz/Basic.lean:457:50: unsolved goals
37:error: Collatz/Basic.lean:446:49: unsolved goals
51:error: Collatz/Basic.lean:439:14: unsolved goals
65:error: build failed
~~~
## build.log 尾部 40 行
~~~
ih : j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hj : j + 1 + 1 ≤ s
hj' : j + 1 ≤ s
hsub : 1 ≤ s - j
hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hp2 : 2 ^ (s - j) % 2 = 0
hmod : 3 ^ j * 2 ^ (s - j) * m % 2 = 0
hm1 : 1 ≤ m
h1 : 1 ≤ 3 ^ j
h2 : 2 ≤ 2 ^ (s - j)
⊢ 2 ≤ 3 ^ j * 2 ^ (s - j) * m
error: Collatz/Basic.lean:446:49: unsolved goals
n s m : Nat
hd : Decomp n s m
j : Nat
ih : j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hj : j + 1 + 1 ≤ s
hj' : j + 1 ≤ s
hsub : 1 ≤ s - j
hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hp2 : 2 ^ (s - j) % 2 = 0
hmod : 3 ^ j * 2 ^ (s - j) * m % 2 = 0
hm1 : 1 ≤ m
hge : 2 ≤ 3 ^ j * 2 ^ (s - j) * m
⊢ (3 ^ j * 2 ^ (s - j) * m - 1) % 2 = 1
error: Collatz/Basic.lean:439:14: unsolved goals
case succ
n s m : Nat
hd : Decomp n s m
j : Nat
ih : j + 1 ≤ s → Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hj : j + 1 + 1 ≤ s
hj' : j + 1 ≤ s
hsub : 1 ≤ s - j
hx : Titer (2 * j) n = 3 ^ j * 2 ^ (s - j) * m - 1
hmid_odd : IsOdd (Titer (2 * j) n)
⊢ Titer (2 * (j + 1)) n = 3 ^ (j + 1) * 2 ^ (s - (j + 1)) * m - 1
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
