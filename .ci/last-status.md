# lean-build 回执（自动回写）

- commit: 8789cab8e9beb78b13fa0f0fbfde68e595f65796
- run_id: 50234691071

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
5:error: Collatz/Basic.lean:432:24: Tactic `rewrite` failed: Did not find an occurrence of the pattern
14:error: Collatz/Basic.lean:464:57: unsolved goals
25:error: Collatz/Basic.lean:489:46: Type mismatch
31:error: Collatz/Basic.lean:500:8: omega could not prove the goal:
64:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/Basic.lean:489:46: Type mismatch
  Nat.pow_succ j 3
has type
  j ^ Nat.succ 3 = j ^ 3 * j
but is expected to have type
  3 ^ (j + 1) = 3 ^ j * 3
error: Collatz/Basic.lean:500:8: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 2
  a ≥ 0
  a + b ≥ 0
where
 a := ↑j
 b := ↑(s - j)
 c := ↑(T (T (Titer (2 * j) n)))
warning: Collatz/Basic.lean:466:16: This simp argument is unused:
  hp2

Hint: Omit it from the simp argument list.
  [apply] simp [Nat.mul_zero, Nat.zero_mod]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
warning: Collatz/Basic.lean:466:21: This simp argument is unused:
  Nat.mul_zero

Hint: Omit it from the simp argument list.
  [apply] simp [hp2, Nat.zero_mod]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
warning: Collatz/Basic.lean:466:35: This simp argument is unused:
  Nat.zero_mod

Hint: Omit it from the simp argument list.
  [apply] simp [hp2, Nat.mul_zero]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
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
