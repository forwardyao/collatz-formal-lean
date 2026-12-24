# CI 判据说明

本文件拆解仓库内六条工作流的**触发条件、判据与回执位置**。
本地构建与测试的常用命令见 [`README.md`](../README.md) 的"本地构建与测试"章节，此处不重复；`checks/` 目录的留证脚本定位见 [`checks/README.md`](../checks/README.md)。

## 一、总览

| 工作流文件 | 工作流名 | 触发条件 | 权限 | 判红条件（概要） |
| --- | --- | --- | --- | --- |
| `lean.yml` | `lean-build` | 任意 push、手动 | `contents: write` | build／test 退出码非 0；`sorry` 计数非 0；守卫哨兵缺失；公理审计异常 |
| `probe.yml` | `probe-risk-markers` | push 且改动 `Collatz/**`、`tools/**` 或本工作流；手动 | `contents: read` | `tools/probe_gate.py` 判阈值超标（硬门：axiom／unsafe／native_decide 必须 0） |
| `docs.yml` | `docs-module-map` | push 到 `main` 且改动 `Collatz/**`、`tools/**` 或本工作流；手动 | `contents: write` | `docs/MODULES.md` 为空或未生成；`py_compile` 或锚点自检失败 |
| `docs-anchor-check.yml` | `docs-anchor-check` | push 形如 `x.y.z` 的 tag；release 发布；手动 | `contents: read` | `docs/MODULES.md` 未覆盖全部 `.lean` 模块 |
| `version-consistency.yml` | `version-consistency` | push 形如 `x.y.z` 的 tag；release 发布；手动 | `contents: read` | tag 名与 `lakefile.toml` 的 `version` 不一致；无法确定比对 tag |
| `ci-status-sentinel.yml` | `ci-status-sentinel` | 每日定时；手动（不在 push 上触发） | `contents: write` | 缺回执文件；缺 `docs/CI-STATUS.md`；台账区块标记或行名被改坏；自动提交／推送失败 |

## 二、逐条判据拆解

### 1. `lean.yml`（`lean-build`）

一次运行拿全回执，靠的是两个设计：build／test 两步都设 `continue-on-error`，失败不中断后续检查；末步按真实退出码定结论。

主要步骤：安装 elan（工具链以仓库 `lean-toolchain` 为准）→ 版本锚点（`lake --version`、`lean --version`）→ 类型检查 `lake build`（产出 `build.log`、`build.exit`）→ 产物诊断（olean 清单）→ 可执行自检（产出 `test.log`、`test.exit`，预期 3 条 ok 加 1 条梅森表）→ 登记真实 `sorry`（整行精确匹配、排除注释，产出 `sorry_list.txt`）→ 六项风险标记探底（**只打印不判红**）→ 汇总回执并把结论写进提交信息 → 判定。

三道门禁：

1. **判定门**：`build.exit` 与 `test.exit` 都必须含 `exit=0`，否则判红；随后 `sorry` 行数必须等于 0（阈值 0），非 0 判红。
2. **`G6.62a` 守卫哨兵门**：`test.log` 必须同时出现 `GUARD H1 result=ok` 与 `GUARD H3 result=ok`，且不得出现 `result=FAIL`。这一条防的是"test 没真跑或跑空也报绿"。
3. **`G6.63a` 公理审计门**：`test.log` 必须含有 `#print axioms` 的输出行（`depends on axioms`），出现 `sorryAx` 直接判红；依赖公理只允许白名单 `propext` 与 `Quot.sound`，出现白名单外公理判红。

> 步骤条件差异（照源码记）：`G6.62a` 未加 `if: always()`，前序"判定"判红时它不会执行；`G6.63a` 加了 `if: always()`，判红时仍会执行并留证。

### 2. `probe.yml`（`probe-risk-markers`）

执行 `python3 tools/probe_gate.py`，结论写入 job summary，并上传 artifact `probe-receipt`。
统计四类风险标记：**硬门**为 axiom、unsafe、native_decide，必须为 0；**软门**为 partial，应为 0，大于 0 只告警不判红。
**阈值以 `tools/probe_gate.py` 为准**，本文件与 `probe.yml` 的注释只是说明，不作为判据出处。

### 3. `docs.yml`（`docs-module-map`）

读源码生成 `docs/MODULES.md` 与 README 的受管区块（AUTO-DOCS），产物非空校验 + `--check-anchors` 锚点自检通过后，若有变化就以 `github-actions[bot]` 身份自动提交回 `main`，提交信息为 `docs: auto-generate module map and README block`；push 被拒时先 rebase 再推。
设有 `concurrency` 分组并 `cancel-in-progress`，同一时间只留最新一次运行。

### 4. `docs-anchor-check.yml`（`docs-anchor-check`）

打 tag 或发布 Release 时执行 `tools/gen_modules.py --check-anchors`，`docs/MODULES.md` 若没覆盖全部 `.lean` 模块就判红，用来拦住"tag 指向一份覆盖不全的文档"。
无论判红与否，都会在 job summary 输出本次 tag 可引用的文档锚点清单。

### 5. `version-consistency.yml`（`version-consistency`）

断言**tag 名必须等于 `lakefile.toml` 的 `version`**。比对来源按优先级取：手动填的 `expected_tag` → 本次 release 的 tag → 本次 push 的 tag → 仓库最近一个 tag；四者都取不到则判红。
由此发版流程固定为两步且顺序不可换：**先改 `lakefile.toml` 的 `version`，再打同名 tag**。手动运行时若版本已改但尚未打 tag，会判红——这是设计意图，不是误报。

### 6. `ci-status-sentinel.yml`（`ci-status-sentinel`）

防**文档滞后**的自动同步器：读取 `.ci/receipt/receipt.txt` 与 `.ci/receipt/oleans.txt` 的实时值，重写 `docs/CI-STATUS.md` 中 `CI-STATUS-BEGIN／END` 区块的"值"列（`build_exit`、`test_exit`、`sorry_count`、`olean_count`、`synced_at`）；四项业务值只要有一项与台账不一致，就改写并以 `github-actions[bot]` 身份提交回默认分支。

判据边界（有意这么切）：

- **四项业务值全部一致时不改写本文件、不产生提交**：脚本先比对 `build_exit`、`test_exit`、`sorry_count`、`olean_count` 与台账现值，四项全部相等即输出 `[sentinel] OK` 并正常退出。因此"某天没有台账提交"是正常状态，不代表哨兵没跑；运行记录在 Actions 的本工作流页可查。
- **数值滞后不判红，自动改**：台账值与实时回执不等时，改完在日志留一条 `::warning::台账曾滞后 key：原=X 实时=Y`。数值本身机器已判定，为它长期挂一盏红灯只会让人学会忽略红灯。
- **`synced_at` 的语义**：记的是最近一次**业务值发生变化**的运行日期（UTC），不是最近一次哨兵运行的日期。业务值不变时该值保持原样。
- **只有结构性故障判红**：缺回执文件、缺台账、区块标记或行名被改坏（机械改写会失准）、自动提交或推送失败。这类问题人必须看一眼。
- **只告警**：`.ci/receipt/` 距上次提交超过 `STALE_DAYS`（现为 14 天）输出 `::warning::`。长期无 push 时回执本来就没有新内容可比，不该判红。
- **自动写回**：权限 `contents: write`。用默认 `GITHUB_TOKEN` 提交不会触发新的工作流运行，提交信息另带 `[skip ci]` 作为第二重保险，因此不会与 `lean-build` 形成互相触发的循环；本工作流自身也只在定时与手动上触发，不在 push 上触发。
- `schedule` 只在**默认分支**上生效，GitHub 对长期不活跃仓库的定时任务可能延迟或暂停；首次合并进 `main` 后用手动运行即可立即验证。

## 三、回执在哪里看

| 位置 | 内容 |
| --- | --- |
| `.ci/last-status.md` | 每次运行的汇总回执，结论同时压成一行写进该次提交信息 |
| `.ci/receipt/` | 逐份原始回执，便于无 artifact 接口时直接取原文 |
| Actions → 选某次运行 → job summary | 同一次运行的可读摘要（probe 的计数表、tag 的锚点清单也写在这里） |

已确认在位的回执文件：`build.exit`（正文 `exit=0`，blob `9200c2a7…`）、`test.exit`（正文 `exit=0`）、`build.log`、`test.log`、`oleans.txt`、`sorry_list.txt`（0 字节）。
探针（probe）的结论只写进 job summary 并上传 artifact `probe-receipt`，`.ci/receipt/` 下**没有** `probe.txt`，去那个目录页找它会找不到。完整清单以目录页实际显示为准。

## 四、人工观察项（截至 2026-12-24）

本表只登记**无法由每次运行自动判定**的观察结论。机器可判项（build／test 退出码、`sorry` 计数、olean 清单条数、版本一致性比对结果）一律不在本文登记状态：实时值以 `.ci/receipt/` 下的回执为准，台账 [`CI-STATUS.md`](CI-STATUS.md) 由 `ci-status-sentinel` 每日自动同步，**人不填写数值**。

| 项 | 状态 | 依据 |
| --- | --- | --- |
| `version-consistency` 的 tag／release 自动触发 | **已验证自动触发成功** | Release `0.1.3` 自动触发本工作流 Run #5（ID `51489940409`）成功；同一事件下 `docs-anchor-check` Run #4（ID `51489940421`）亦成功 |
| `probe` 判红分支 | **未做用例验证** | 造用例需改 `.lean` 源码，主动不做，等真实超标自然验证 |
| Node.js 20 弃用告警 | **已消除** | `@v4` 时代的 Run #130 有告警，升 `@v7` 后 Run #131 无告警 |
