# lean-build 回执（自动回写）

- commit: 53c654cf5c01baa7c8dabbfacca06fef8f0d69ad
- run_id: 52508742100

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
.lake/build/lib/lean/Collatz/Arith.olean
.lake/build/lib/lean/Collatz/Basic.olean
.lake/build/lib/lean/Collatz/Q4S2.olean
.lake/build/lib/lean/Collatz/R1Chain.olean
.lake/build/lib/lean/Collatz/R2M2.olean
.lake/build/lib/lean/Collatz/R2M4.olean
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
✔ [2/13] Built Collatz.Arith (282ms)
✔ [3/13] Built Collatz.Basic (894ms)
✔ [4/13] Built Collatz.R5Agg (780ms)
✔ [5/13] Built Collatz.R2Seg (1.6s)
✔ [6/13] Built Collatz.R7Seg (1.9s)
✔ [7/13] Built Collatz.R1Chain (1.7s)
✔ [8/13] Built Collatz.R2M2 (601ms)
✔ [9/13] Built Collatz.RiseRun (2.7s)
✔ [10/13] Built Collatz.R2M4 (233ms)
✔ [11/13] Built Collatz.Q4S2 (447ms)
✔ [12/13] Built Collatz (204ms)
Build completed successfully (13 jobs).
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
'Collatz.r7_Titer_seg_closed' depends on axioms: [propext, Quot.sound]
'Collatz.r7_Titer_seg_closed_end' depends on axioms: [propext, Quot.sound]
"GUARD H1 result=ok n=20000 bound=5000"
"GUARD H3 result=ok n=3000 bound=5000"
~~~
## sorry 清单（以下为实际命中行，目标 0 处）
~~~
~~~
