# lean-build 回执（自动回写）

- commit: d07a31ae8163a736f03357732f82a35cf71480ea
- run_id: 52255189452

## 版本锚点
~~~
Lake version 5.0.0-src+eb6cafb (Lean version 4.35.0)
Lean (version 4.35.0, x86_64-unknown-linux-gnu, commit eb6cafb7290e8bd5f2937522d8d804f58f02bafc, Release)
~~~
## 退出码（0 为通过）
~~~
exit=1
exit=0
~~~
## olean 产物清单
~~~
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
11:error: Collatz/R2M2.lean:26:9: unsolved goals
15:error: Collatz/R2M2.lean:38:9: unsolved goals
19:error: Collatz/R2M2.lean:44:27: omega could not prove the goal:
31:error: Collatz/R2M2.lean:89:8: omega could not prove the goal:
43:error: Collatz/R2M2.lean:91:27: omega could not prove the goal:
58:error: Collatz/R2M2.lean:137:15: omega could not prove the goal:
69:error: Collatz/R2M2.lean:160:8: Tactic `rewrite` failed: Did not find an occurrence of the pattern
97:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/R2M2.lean:137:15: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 4
  a ≥ 0
  a ≥ 0
  128*a - c ≥ -22
where
 a := ↑m / 16
 b := ↑(vseg 3 m)
 c := ↑n
error: Collatz/R2M2.lean:160:8: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  128
in the target expression
  2 ^ 7 ≤ 2 ^ (3 + vseg 3 m)

n m : Nat
hd : Decomp n 3 m
hm16 : m % 16 = 3
hs : 1 ≤ 3
hm : IsOdd m
hv : 4 ≤ vseg 3 m
hm3 : 3 ≤ m
p3 : 3 ^ 3 = 27
p8 : 2 ^ 3 = 8
p7 : 2 ^ 7 = 128
hn : n = 8 * m - 1
h2s : Titer (2 * 3) n = 27 * m - 1
hmul : 27 * m - 1 = 2 ^ vseg 3 m * Dseg 3 m
hpos : 1 ≤ 27 * m - 1
hD1 : 1 ≤ Dseg 3 m
hdown : Titer (vseg 3 m) (27 * m - 1) = Dseg 3 m
hfull : Titer (2 * 3 + vseg 3 m) n = Dseg 3 m
h : 2 ^ 7 ≤ 2 ^ (3 + vseg 3 m)
⊢ 2 ^ (3 + vseg 3 m) ≥ 128
✔ [9/12] Built Collatz.RiseRun (2.9s)
✔ [10/12] Built Collatz.Q4S2 (476ms)
Some required targets logged failures:
- Collatz.R2M2
error: build failed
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
