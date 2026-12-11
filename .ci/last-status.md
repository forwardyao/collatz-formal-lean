# lean-build 回执（自动回写）

- commit: f301768c859404f478942045964260ccb640c002
- run_id: 48735907283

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
.lake/build/lib/lean/Collatz/RiseRun.olean
~~~
## build.log 中的 error 行（最多 30 条）
~~~
52:error: Collatz/R2Seg.lean:57:3: unknown tactic
53:error: Collatz/R2Seg.lean:43:79: unsolved goals
61:error: Collatz/R2Seg.lean:82:3: unknown tactic
62:error: Collatz/R2Seg.lean:79:61: unsolved goals
69:error: Collatz/R2Seg.lean:168:3: unknown tactic
70:error: Collatz/R2Seg.lean:165:32: unsolved goals
101:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/R2Seg.lean:79:61: unsolved goals
s m : Nat
hs : 1 ≤ s
hm : IsOdd m
h2s : 0 < 2 ^ s
hm1 : 1 ≤ m
⊢ Dseg s m < 2 ^ s * m - 1 ↔ m * (2 ^ (s + vseg s m) - 3 ^ s) > 2 ^ vseg s m - 1
error: Collatz/R2Seg.lean:168:3: unknown tactic
error: Collatz/R2Seg.lean:165:32: unsolved goals
s m : Nat
hs2 : 2 ≤ s
hm : IsOdd m
hv : vseg s m = 1
h2s : 0 < 2 ^ s
hs : 1 ≤ s
⊢ Dseg s m > 2 ^ s * m - 1
⚠ [4/8] Built Collatz.R1Chain (1.2s)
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
✔ [5/8] Built Collatz.RiseRun (1.6s)
✔ [6/8] Built Collatz.Q4S2 (386ms)
Some required targets logged failures:
- Collatz.R2Seg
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
