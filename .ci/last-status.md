# lean-build 回执（自动回写）

- commit: 31b57393e5e6851c3b310a372a630b2fe0a61bda
- run_id: 50728297065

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
.lake/build/lib/lean/Collatz/R5Agg.olean
.lake/build/lib/lean/Collatz/RiseRun.olean
~~~
## build.log 中的 error 行（最多 30 条）
~~~
5:error: Collatz/R7Seg.lean:2:2: unexpected identifier; expected command
6:error: Collatz/R7Seg.lean:5:41: invalid 'import' command, it must be used in the beginning of the file
15:error: build failed
~~~
## build.log 尾部 40 行
~~~
info: collatz: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✖ [2/10] Building Collatz.R7Seg (265ms)
trace: .> LEAN_PATH=/home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean /home/runner/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean /home/runner/work/collatz-formal-lean/collatz-formal-lean/Collatz/R7Seg.lean -o /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R7Seg.olean -i /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R7Seg.ilean -c /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R7Seg.c --setup /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R7Seg.setup.json --json
error: Collatz/R7Seg.lean:2:2: unexpected identifier; expected command
error: Collatz/R7Seg.lean:5:41: invalid 'import' command, it must be used in the beginning of the file
✔ [3/10] Built Collatz.Basic (998ms)
✔ [4/10] Built Collatz.R5Agg (1.4s)
✔ [5/10] Built Collatz.R2Seg (1.4s)
✔ [6/10] Built Collatz.R1Chain (1.9s)
✔ [7/10] Built Collatz.RiseRun (2.3s)
✔ [8/10] Built Collatz.Q4S2 (475ms)
Some required targets logged failures:
- Collatz.R7Seg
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
