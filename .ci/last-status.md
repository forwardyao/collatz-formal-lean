# lean-build 回执（自动回写）

- commit: d3cadfb0806fb4b58963d65b920cc73b8519c272
- run_id: 50241488910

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
5:error: Collatz/Basic.lean:404:8: `Collatz.one_le_pow_two` has already been declared
6:error: Collatz/Basic.lean:480:57: unsolved goals
17:error: Collatz/Basic.lean:505:46: Type mismatch
23:error: Collatz/Basic.lean:516:8: omega could not prove the goal:
56:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/Basic.lean:505:46: Type mismatch
  Nat.pow_succ j 3
has type
  j ^ Nat.succ 3 = j ^ 3 * j
but is expected to have type
  3 ^ (j + 1) = 3 ^ j * 3
error: Collatz/Basic.lean:516:8: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 2
  a ≥ 0
  a + b ≥ 0
where
 a := ↑j
 b := ↑(s - j)
 c := ↑(T (T (Titer (2 * j) n)))
warning: Collatz/Basic.lean:482:16: This simp argument is unused:
  hp2

Hint: Omit it from the simp argument list.
  [apply] simp [Nat.mul_zero, Nat.zero_mod]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
warning: Collatz/Basic.lean:482:21: This simp argument is unused:
  Nat.mul_zero

Hint: Omit it from the simp argument list.
  [apply] simp [hp2, Nat.zero_mod]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
warning: Collatz/Basic.lean:482:35: This simp argument is unused:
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
