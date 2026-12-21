# collatz-formal-lean

考拉兹（Collatz / 3n+1）猜想的 Lean 4 形式化工作仓库。零 Mathlib 依赖，目标是用最小自足的基础层承载 R1–R7 各条线的可编译引理。

## 工具链
- Lean 4.35.0 / Lake 5.0.0（见 `lean-toolchain`、`lakefile.toml`）
- 不依赖 Mathlib，所有引理零外部库自证。

## 模块结构
- `Collatz/Basic.lean` —— 基础定义层：T / C / v2 / IsOdd / IsEven / Decomp / Titer 及通用算术引理。
- `Collatz/RiseRun.lean` —— 上升段与 Run 线。
- `Collatz/R1Chain.lean` —— R1 链条（命名空间 `Collatz.R1`）。
- `Collatz/R2Seg.lean` / `Collatz/R7Seg.lean` —— 段线。
- `Collatz/R5Agg.lean` —— R5 汇总。
- `Collatz/Q4S2.lean` —— Q4-S2。
- `Collatz/Test.lean` —— 数值自检（`#guard`/`#eval`），不进 build 图，由 CI 单跑。
- `Collatz.lean` —— 总入口，导入上述 7 个库模块。

## 构建与自检
```bash
lake build                                   # 编译 7 模块
lake env lean Collatz/Test.lean              # 数值自检
