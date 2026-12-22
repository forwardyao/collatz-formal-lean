# lean-build 回执（自动回写）

- commit: fa89d202bf9fb5574a1fa8cf21fd0f049ef4c6ce
- run_id: 50981024256

## 版本锚点
~~~
Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)
Lean (version 4.35.0, x86_64-unknown-linux-gnu, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)
~~~
## 退出码（0 为通过）
~~~
exit=0
exit=1
~~~
## olean 产物清单
~~~
.lake/build/lib/lean/Collatz.olean
.lake/build/lib/lean/Collatz/Arith.olean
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
✔ [2/11] Built Collatz.Arith (214ms)
✔ [3/11] Built Collatz.Basic (717ms)
✔ [4/11] Built Collatz.R5Agg (422ms)
✔ [5/11] Built Collatz.R2Seg (887ms)
✔ [6/11] Built Collatz.R7Seg (1.7s)
✔ [7/11] Built Collatz.R1Chain (1.5s)
✔ [8/11] Built Collatz.RiseRun (2.1s)
✔ [9/11] Built Collatz.Q4S2 (370ms)
✔ [10/11] Built Collatz (153ms)
Build completed successfully (11 jobs).
~~~
## test.log 中的 error 行（最多 30 条）
~~~
16:Collatz/Test.lean:80:14: error(lean.unknownIdentifier): Unknown constant `Collatz.r7_Titer_seg_closed`
17:Collatz/Test.lean:81:14: error(lean.unknownIdentifier): Unknown constant `Collatz.r7_Titer_seg_closed_end`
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
Collatz/Test.lean:80:14: error(lean.unknownIdentifier): Unknown constant `Collatz.r7_Titer_seg_closed`
Collatz/Test.lean:81:14: error(lean.unknownIdentifier): Unknown constant `Collatz.r7_Titer_seg_closed_end`
"GUARD H1 result=ok n=20000 bound=5000"
"GUARD H3 result=ok n=3000 bound=5000"
~~~
## sorry 清单（以下为实际命中行，目标 0 处）
~~~
~~~
