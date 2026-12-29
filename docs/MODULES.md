# Collatz 形式化库 · 模块地图

> 本文件由 CI 自动生成（`.github/workflows/docs.yml`），请勿手工编辑。
> 单一事实来源是 `.lean` 源码：新增模块、改名或增删声明后，CI 会重新生成本文件。

共 12 个模块，定理/引理 117 条、定义 27 条、结构/归纳类型 0 条。

| 模块 | 文件 | 行数 | 定理 | 定义 | 结构 | 自述 |
| --- | --- | --- | --- | --- | --- | --- |
| Arith | `Collatz/Arith.lean` | 67 | 6 | 0 | 0 | Collatz.Arith |
| Basic | `Collatz/Basic.lean` | 379 | 27 | 9 | 0 | Collatz 形式化线 · 层级 L3 基础定义 |
| Q4S2 | `Collatz/Q4S2.lean` | 147 | 2 | 0 | 0 | Collatz 形式化线 · Q4 合入：s=2 整类判据（c=1 / RiseRun 全刻画实例） |
| R1Chain | `Collatz/R1Chain.lean` | 274 | 24 | 3 | 0 | Collatz 形式化线 · R1 陈述 v1.1（零外部依赖 · CI 修正版） |
| R2M2 | `Collatz/R2M2.lean` | 189 | 8 | 0 | 0 | Collatz 形式化线 · M2 下降特例（靶点 s = 3, m ≡ 3 [mod 16]） |
| R2M4 | `Collatz/R2M4.lean` | 34 | 2 | 1 | 0 | Collatz 形式化线 · M4 受限下降引理（靶类 s = 3, m ≡ 3 [mod 16]） |
| R2Seg | `Collatz/R2Seg.lean` | 177 | 5 | 0 | 0 | Collatz 形式化线 · R2 段判据 v7（R4 攻坚 · 零外部依赖） |
| R5Agg | `Collatz/R5Agg.lean` | 126 | 10 | 1 | 0 | （源码未写模块注释） |
| R7Seg | `Collatz/R7Seg.lean` | 179 | 2 | 0 | 0 | （源码未写模块注释） |
| RiseRun | `Collatz/RiseRun.lean` | 428 | 31 | 2 | 0 | Collatz 形式化线 · 层 L3 主定理陈述 |
| Test | `Collatz/Test.lean` | 90 | 0 | 11 | 0 | （源码未写模块注释） |
| Collatz | `Collatz.lean` | 15 | 0 | 0 | 0 | （源码未写模块注释） |

---

## Arith（`Collatz/Arith.lean`，67 行）

> Collatz.Arith

**定理 / 引理（6）**：`lt_two_pow`、`one_le_pow_two`、`two_pow_mod_two`、`le_mul_of_one_le_left`、`le_mul_of_one_le_right`、`two_le_two_pow`

## Basic（`Collatz/Basic.lean`，379 行）

> Collatz 形式化线 · 层级 L3 基础定义

**定理 / 引理（27）**：`v2_succ`、`v2_two_mul_succ`、`v2_odd`、`mod_two_two_mul_succ`、`v2_two_mul_odd`、`one_le_pow_three`、`pow_three_pos`、`isOdd_mul`、`isOdd_pow_three`、`isEven_of_isOdd_sub_one`、`seg_end_even`、`v2_zero`、`v2_pos_of_isEven`、`v2_eq_zero_iff`、`sub_one_mod_four`、`v2_eq_one_iff_mod_four`、`three_pow_mod_four`、`three_pow_mul_mod_four`、`vseg_pos`、`vseg_eq_one_iff`、`dvd_pow_v2_aux`、`dvd_pow_v2`、`pow_v2_mul_div_self`、`v2_div_pow_v2_aux`、`v2_div_pow_v2`、`T_two_step`、`Titer_succ`

**定义 / 缩写（9）**：`T`、`v2`、`C`、`IsOdd`、`Decomp`、`IsEven`、`vseg`、`Dseg`、`Titer`

## Q4S2（`Collatz/Q4S2.lean`，147 行）

> Collatz 形式化线 · Q4 合入：s=2 整类判据（c=1 / RiseRun 全刻画实例）

**定理 / 引理（2）**：`q4_s2_rise`、`q4_s2_fall`

## R1Chain（`Collatz/R1Chain.lean`，274 行）

> Collatz 形式化线 · R1 陈述 v1.1（零外部依赖 · CI 修正版）

**定理 / 引理（24）**：`one_le_pow_two`、`one_le_pow_three`、`pow_two_pos`、`pow_three_pos`、`pow_two_eq_two_mul`、`isEven_mul`、`isEven_pow_two`、`isOdd_mul`、`isOdd_pow_three`、`isOdd_of_isEven_sub_one`、`isEven_of_isOdd_sub_one`、`A_two_mul_sub_one`、`A_chain_step`、`chain_formula`、`chain_odd`、`chain_end_even`、`v2_zero`、`v2_pos_of_isEven`、`v2_eq_zero_iff`、`sub_one_mod_four`、`v2_eq_one_iff_mod_four`、`three_pow_mod_four`、`three_pow_mul_mod_four`、`r1_v2`

**定义 / 缩写（3）**：`A`、`Aiter`、`IsEven`

## R2M2（`Collatz/R2M2.lean`，189 行）

> Collatz 形式化线 · M2 下降特例（靶点 s = 3, m ≡ 3 [mod 16]）

**定理 / 引理（8）**：`Titer_add`、`Titer_pow_two_mul`、`nat_mul_le_mul_left`、`pow_two_le_pow_two`、`v2_two_mul`、`v2_pow_two_mul`、`m2_vseg_ge_four`、`m2_descend_s3`

## R2M4（`Collatz/R2M4.lean`，34 行）

> Collatz 形式化线 · M4 受限下降引理（靶类 s = 3, m ≡ 3 [mod 16]）

**定理 / 引理（2）**：`tgt3E`、`m4_descend_tgt3`

**定义 / 缩写（1）**：`Tgt3`

## R2Seg（`Collatz/R2Seg.lean`，177 行）

> Collatz 形式化线 · R2 段判据 v7（R4 攻坚 · 零外部依赖）

**定理 / 引理（5）**：`Dseg_mul`、`Dseg_odd`、`seg_descend_iff`、`pow_two_le_three`、`seg_rise`

## R5Agg（`Collatz/R5Agg.lean`，126 行）

**定理 / 引理（10）**：`r5_one_le_of_isOdd`、`r5_mul_pos`、`r5_v2_two_mul`、`r5_two_pow_pos`、`r5_v2_pow_two_mul`、`r5_bind_s_eq_v2`、`r5b_rhs_vseg_zero`、`r5b_kcrit_mono`、`r5b_coeff_pos`、`r5b_T_of_isOdd`

**定义 / 缩写（1）**：`r5_kcrit`

## R7Seg（`Collatz/R7Seg.lean`，179 行）

**定理 / 引理（2）**：`r7_Titer_seg_closed`、`r7_Titer_seg_closed_end`

## RiseRun（`Collatz/RiseRun.lean`，428 行）

> Collatz 形式化线 · 层 L3 主定理陈述

**定理 / 引理（31）**：`C_gt_self_of_mod4_three`、`v2_four_mul`、`C_lt_self_of_mod4_one`、`two_pow_even`、`itC_C_comm`、`C_of_two_mul_odd`、`three_mul_sub_one_add_one`、`isOdd_sub_one_of_even`、`one_le_three_pow_mul`、`three_mul_eq_two_mul`、`even_three_pow_mul`、`iterate_closed_form`、`isOdd_three_pow`、`four_dvd_three_pow_mul`、`four_mul_sub_one_mod`、`three_pow_mul_sub_one_mod4`、`three_pow_mul_mod4_one`、`iterate_mod4_three`、`iterate_mod4_one`、`v2_one`、`v2_two`、`v2_four`、`C_one`、`riseRunFuel_step`、`riseRunFuel_stop`、`isOdd_of_decomp`、`riseRunFuel_decomp`、`v2_two_mul_gen`、`decomp_pow_v2`、`riseRun_eq`、`mersenne_riseRun`

**定义 / 缩写（2）**：`itC`、`riseRunFuel`

## Test（`Collatz/Test.lean`，90 行）

**定义 / 缩写（11）**：`rr`、`oddsUpTo`、`oddPart`、`cf`、`badH1`、`badH2`、`badH3`、`mersenneRows`、`step`、`everHitOne`、`findCounter`

## Collatz（`Collatz.lean`，15 行）

（本文件未检出声明）

