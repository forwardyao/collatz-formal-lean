# lean-build 回执（自动回写）

- commit: 0f05cc1ae4f43384502fd27f815aa295f86306fe
- run_id: 48762489290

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
52:error: Collatz/R2Seg.lean:61:6: omega could not prove the goal:
65:error: Collatz/R2Seg.lean:85:36: Application type mismatch: The argument
73:error: Collatz/R2Seg.lean:87:38: Application type mismatch: The argument
81:error: Collatz/R2Seg.lean:111:18: Tactic `rewrite` failed: Did not find an occurrence of the pattern
108:error: Collatz/R2Seg.lean:123:12: Tactic `rewrite` failed: Did not find an occurrence of the pattern
135:error: Collatz/R2Seg.lean:163:36: Application type mismatch: The argument
143:error: Collatz/R2Seg.lean:165:38: Application type mismatch: The argument
151:error: Collatz/R2Seg.lean:176:43: Application type mismatch: The argument
182:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/R2Seg.lean:165:38: Application type mismatch: The argument
  Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1
has type
  3 ^ s * 1 ≤ 3 ^ s * m
but is expected to have type
  3 ^ s ≤ 3 ^ s * m
in the application
  Nat.le_trans (one_le_pow_three s) (Nat.mul_le_mul (Nat.le_refl (3 ^ s)) hm1)
error: Collatz/R2Seg.lean:176:43: Application type mismatch: The argument
  s
has type
  Nat
of sort `Type` but is expected to have type
  2 ≤ ?m.342
of sort `Prop` in the application
  pow_two_le_three s
⚠ [4/8] Built Collatz.R1Chain (1.9s)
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
✔ [5/8] Built Collatz.RiseRun (2.2s)
✔ [6/8] Built Collatz.Q4S2 (488ms)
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
