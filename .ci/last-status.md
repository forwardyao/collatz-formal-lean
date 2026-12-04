# lean-build 回执（自动回写）

- commit: d605423a2e5110ce8ebb3251b56fb00f5f664d36
- run_id: 47294494881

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
.lake/build/lib/lean/Collatz/RiseRun.olean
~~~
## build.log 中的 error 行（最多 30 条）
~~~
24:error: Collatz/R1Chain.lean:271:6: Unknown identifier `v2_eq_one_mod_four_helper`
25:error: Collatz/R1Chain.lean:256:82: unsolved goals
39:error: build failed
~~~
## build.log 尾部 40 行
~~~
info: collatz: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/7] Built Collatz.Basic (265ms)
✖ [3/7] Building Collatz.R1Chain (877ms)
trace: .> LEAN_PATH=/home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean /home/runner/.elan/toolchains/leanprover--lean4---v4.35.0/bin/lean /home/runner/work/collatz-formal-lean/collatz-formal-lean/Collatz/R1Chain.lean -o /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R1Chain.olean -i /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/lib/lean/Collatz/R1Chain.ilean -c /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R1Chain.c --setup /home/runner/work/collatz-formal-lean/collatz-formal-lean/.lake/build/ir/Collatz/R1Chain.setup.json --json
warning: Collatz/R1Chain.lean:168:36: Variable name `hs` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _hs

Note: This linter can be disabled with `set_option linter.unusedVariables false`
warning: Collatz/R1Chain.lean:188:19: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
warning: Collatz/R1Chain.lean:216:12: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
warning: Collatz/R1Chain.lean:223:12: `if_neg` has been deprecated: Use `ite_eq_right` instead

Hint: Replace the deprecated name:
  i̵f̵_̵n̵e̵g̵i̲t̲e̲_̲e̲q̲_̲r̲i̲g̲h̲t̲
error: Collatz/R1Chain.lean:271:6: Unknown identifier `v2_eq_one_mod_four_helper`
error: Collatz/R1Chain.lean:256:82: unsolved goals
s m : Nat
hs : 1 ≤ s
hm : IsOdd m
hm1 : 1 ≤ m
h3s : 3 ≤ 3 ^ s
hprod : 3 ≤ 3 ^ s * m
hK : 1 ≤ 3 ^ s * m - 1
hx : 1 ≤ 3 ^ s * m
⊢ v2 (3 ^ s * m - 1) = 1 ↔ s % 2 = 0 ∧ m % 4 = 3 ∨ s % 2 = 1 ∧ m % 4 = 1
✔ [4/7] Built Collatz.RiseRun (1.3s)
✔ [5/7] Built Collatz.Q4S2 (358ms)
Some required targets logged failures:
- Collatz.R1Chain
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
