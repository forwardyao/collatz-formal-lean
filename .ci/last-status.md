# lean-build 回执（自动回写）

- commit: 240b52f458a8c8dbfda9ca25fa1d1db421e25ca7
- run_id: 50730781343

## 版本锚点
~~~
Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)
Lean (version 4.35.0, x86_64-unknown-linux-gnu, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)
~~~
## 退出码（0 为通过）
~~~
exit=0
exit=0
~~~
## olean 产物清单
~~~
.lake/build/lib/lean/Collatz.olean
.lake/build/lib/lean/Collatz/Basic.olean
.lake/build/lib/lean/Collatz/Q4S2.olean
.lake/build/lib/lean/Collatz/R1Chain.olean
.lake/build/lib/lean/Collatz/R2Seg.olean
.lake/build/lib/lean/Collatz/R5Agg.olean
.lake/build/lib/lean/Collatz/R7Seg.olean
.lake/build/lib/lean/Collatz/RiseRun.olean
~~~
## build.log 中的 error 行（最多 30 条）
~~~
~~~
## build.log 尾部 40 行
~~~
info: collatz: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/10] Built Collatz.Basic (661ms)
✔ [3/10] Built Collatz.R5Agg (691ms)
✔ [4/10] Built Collatz.R2Seg (921ms)
⚠ [5/10] Built Collatz.R7Seg (1.2s)
warning: Collatz/R7Seg.lean:152:15: This simp argument is unused:
  Nat.mul_assoc

Hint: Omit it from the simp argument list.
  [apply] simp only [Nat.mul_comm, Nat.mul_left_comm]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
✔ [6/10] Built Collatz.R1Chain (1.0s)
✔ [7/10] Built Collatz.RiseRun (1.8s)
✔ [8/10] Built Collatz.Q4S2 (327ms)
✔ [9/10] Built Collatz (172ms)
Build completed successfully (10 jobs).
~~~
## test.log 中的 error 行（最多 30 条）
~~~
~~~
## test.log 尾部 60 行
~~~
"H1 ok: 20000 odds, no counterexample"
"H2 ok: 20000 odds, no counterexample"
"H3 ok: 3000 odds x all rise steps"
[(1, 0, 1),
 (2, 1, 5),
 (3, 2, 17),
 (4, 3, 53),
 (5, 4, 161),
 (6, 5, 485),
 (7, 6, 1457),
 (8, 7, 4373),
 (9, 8, 13121),
 (10, 9, 39365),
 (11, 10, 118097),
 (12, 11, 354293)]
~~~
## sorry 清单（应 7 处）
~~~
~~~
