# lean-build 回执（自动回写）

- commit: 0479d1205e2e126ee70ed155d745155cf7efe8be
- run_id: 49509107627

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
.lake/build/lib/lean/Collatz/Basic.olean
.lake/build/lib/lean/Collatz/Q4S2.olean
.lake/build/lib/lean/Collatz/R1Chain.olean
.lake/build/lib/lean/Collatz/R2Seg.olean
.lake/build/lib/lean/Collatz/RiseRun.olean
~~~
## build.log 中的 error 行（最多 30 条）
~~~
6:error: Collatz/R5Agg.lean:38:48: Function expected at
13:error: Collatz/R5Agg.lean:38:64: Expected type must not contain metavariables
21:error: build failed
~~~
## build.log 尾部 40 行
~~~
info: collatz: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/9] Built Collatz.Basic (976ms)
✖ [3/9] Building Collatz.R5Agg (761ms)
trace: .> LEAN_PATH=/home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean /home/runner/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean /home/runner/work/collatz-formal-lean/collatz-formal-lean/Collatz/R5Agg.lean -o /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R5Agg.olean -i /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R5Agg.ilean -c /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R5Agg.c --setup /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R5Agg.setup.json --json
error: Collatz/R5Agg.lean:38:48: Function expected at
  Nat.pow_pos ?m.49
but this term has type
  0 < ?m.47 ^ ?m.48

Note: Expected a function because this term is being applied to the argument
  k
error: Collatz/R5Agg.lean:38:64: Expected type must not contain metavariables
  0 < ?m.47
✔ [4/9] Built Collatz.R2Seg (1.2s)
✔ [5/9] Built Collatz.R1Chain (2.1s)
✔ [6/9] Built Collatz.RiseRun (2.4s)
✔ [7/9] Built Collatz.Q4S2 (498ms)
Some required targets logged failures:
- Collatz.R5Agg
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
~~~
## sorry 清单（应 7 处）
~~~
~~~
