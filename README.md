# Collatz Formal (Lean 4)

A Lean 4 formalization project around the Collatz conjecture.

> **Status: work in progress.** This is an ongoing research effort.
> Nothing here is a proof of the Collatz conjecture; the full proof goal
> has not been reached, and parts are still being built.

## What is this

Machine-checked (Lean 4) components related to the Collatz problem —
definitions, arithmetic lemmas and partial results — developed step by step
with continuous verification.

## Layout

- `Collatz/` — the Lean 4 library sources.
- `.github/workflows/` — continuous integration (build and checks).
- `.ci/` — machine-generated CI receipts (status snapshots).

## Building

Requires the Lean toolchain pinned in `lean-toolchain`.

```
lake build
```

## Notes

Sources carry `sorry` placeholders where results are not yet established.
The CI pipeline reports the current count; a non-zero count simply means the
work is unfinished.

The `sorry` check matches a line whose only content is `sorry`, so inline forms
such as `by sorry` or `:= sorry` are not counted; a zero `sorry` count therefore
does not prove the absence of placeholders written in that form.

## Releasing

1. Bump `version` in `lakefile.toml`.
2. Create a tag with the exact same string, no `v` prefix (for example `0.1.3`).
3. Publish the GitHub Release.

The `version-consistency` workflow fails when the tag and the `lakefile.toml`
version differ. A `v` prefix counts as a difference.

<!-- BEGIN AUTO-DOCS -->
## 项目结构

| 模块 | 文件 | 行数 | 定理 | 定义 | 结构 |
| --- | --- | --- | --- | --- | --- |
| Arith | `Collatz/Arith.lean` | 67 | 6 | 0 | 0 |
| Basic | `Collatz/Basic.lean` | 379 | 27 | 9 | 0 |
| Q4S2 | `Collatz/Q4S2.lean` | 147 | 2 | 0 | 0 |
| R1Chain | `Collatz/R1Chain.lean` | 274 | 24 | 3 | 0 |
| R2M2 | `Collatz/R2M2.lean` | 189 | 8 | 0 | 0 |
| R2M4 | `Collatz/R2M4.lean` | 34 | 2 | 1 | 0 |
| R2Seg | `Collatz/R2Seg.lean` | 177 | 5 | 0 | 0 |
| R5Agg | `Collatz/R5Agg.lean` | 126 | 10 | 1 | 0 |
| R7Seg | `Collatz/R7Seg.lean` | 179 | 2 | 0 | 0 |
| RiseRun | `Collatz/RiseRun.lean` | 428 | 31 | 2 | 0 |
| Test | `Collatz/Test.lean` | 90 | 0 | 11 | 0 |
| Collatz | `Collatz.lean` | 16 | 0 | 0 | 0 |

完整的模块地图（含全部定理名与模块自述）见 [`docs/MODULES.md`](docs/MODULES.md)。

## 本地构建与测试

- Lean 版本：`leanprover/lean4:v4.35.0`（见 [`lean-toolchain`](lean-toolchain)）
- 构建：`lake build`
- 测试：lakefile 中未定义可执行 target，以 CI 自检（build / sorry / 公理审计）为准

CI 在每次推送时对账 `build=0 / test=0 / sorry=0`。

> 本区块由 CI 自动生成，请勿手工编辑；如需调整请改 `tools/gen_modules.py`。
<!-- END AUTO-DOCS -->
