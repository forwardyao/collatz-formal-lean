# lean-build 回执（自动回写）

- commit: a7a94f70752b9f077156f7da643a9db22dd23d32
- run_id: 47290470024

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
6:error: Collatz/R1Chain.lean:36:24: Function expected at
13:error: Collatz/R1Chain.lean:36:40: Expected type must not contain metavariables
15:error: Collatz/R1Chain.lean:40:24: Function expected at
22:error: Collatz/R1Chain.lean:40:40: Expected type must not contain metavariables
24:error: Collatz/R1Chain.lean:64:2: No goals to be solved
25:error: Collatz/R1Chain.lean:98:27: Function expected at
32:error: Collatz/R1Chain.lean:98:43: Expected type must not contain metavariables
34:error: Collatz/R1Chain.lean:99:37: Function expected at
41:error: Collatz/R1Chain.lean:99:53: Expected type must not contain metavariables
43:error: Collatz/R1Chain.lean:118:9: unsolved goals
50:error: Collatz/R1Chain.lean:133:28: omega could not prove the goal:
55:error: Collatz/R1Chain.lean:139:27: Function expected at
62:error: Collatz/R1Chain.lean:139:43: Expected type must not contain metavariables
64:error: Collatz/R1Chain.lean:140:33: Function expected at
71:error: Collatz/R1Chain.lean:140:49: Expected type must not contain metavariables
73:error: Collatz/R1Chain.lean:152:27: Function expected at
80:error: Collatz/R1Chain.lean:152:43: Expected type must not contain metavariables
86:error: Collatz/R1Chain.lean:173:5: unknown tactic
87:error: Collatz/R1Chain.lean:172:2: unsolved goals
93:error: Collatz/R1Chain.lean:170:70: unsolved goals
106:error: Collatz/R1Chain.lean:212:8: No goals to be solved
107:error: Collatz/R1Chain.lean:216:8: No goals to be solved
112:error: build failed
~~~
## build.log 尾部 40 行
~~~
error: Collatz/R1Chain.lean:152:27: Function expected at
  Nat.pow_pos ?m.83
but this term has type
  0 < ?m.81 ^ ?m.82

Note: Expected a function because this term is being applied to the argument
  s
error: Collatz/R1Chain.lean:152:43: Expected type must not contain metavariables
  0 < ?m.81
warning: Collatz/R1Chain.lean:167:19: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
error: Collatz/R1Chain.lean:173:5: unknown tactic
error: Collatz/R1Chain.lean:172:2: unsolved goals
case mp
n : Nat
hn : 1 ≤ n
hz : v2 n = 0
⊢ IsOdd n
error: Collatz/R1Chain.lean:170:70: unsolved goals
case mpr
n : Nat
hn : 1 ≤ n
⊢ IsOdd n → v2 n = 0
warning: Collatz/R1Chain.lean:193:12: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
warning: Collatz/R1Chain.lean:200:12: `if_neg` has been deprecated: Use `ite_eq_right` instead

Hint: Replace the deprecated name:
  i̵f̵_̵n̵e̵g̵i̲t̲e̲_̲e̲q̲_̲r̲i̲g̲h̲t̲
error: Collatz/R1Chain.lean:212:8: No goals to be solved
error: Collatz/R1Chain.lean:216:8: No goals to be solved
✔ [4/7] Built Collatz.RiseRun (2.2s)
✔ [5/7] Built Collatz.Q4S2 (549ms)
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
