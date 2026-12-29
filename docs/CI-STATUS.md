# CI 机器可判项台账

本文件登记**由 CI 自动判定**的项的当前值，供 [`CI.md`](CI.md) 引用。说明文档只引用本表，不复制数值。

- **谁写数值**：`ci-status-sentinel` 工作流。每日定时与手动运行时，读取 `.ci/receipt/` 的实时回执；四项业务值（`build_exit`／`test_exit`／`sorry_count`／`olean_count`）只要有一项与台账不一致，就重写下方区块的值列并以 `github-actions[bot]` 身份提交回 `main`；四项全部一致时不改写本文件，因此那天没有提交属正常。
- **人要不要维护**：**数值列不用人填**。新增／删除 `.lean` 模块后 `olean_count` 变了，哨兵下一次运行自动跟上。
- **什么时候才需要人管**：本表结构被改坏时（改行名、删区块标记、动列数），哨兵无法机械改写，会判红；此时按本文件原样恢复表格即可。

<!-- CI-STATUS-BEGIN -->
| key | 值 | 实时来源 |
| --- | --- | --- |
| build_exit | 0 | `.ci/receipt/receipt.txt` 的 `build=` |
| test_exit | 0 | `.ci/receipt/receipt.txt` 的 `test=` |
| sorry_count | 0 | `.ci/receipt/receipt.txt` 的 `sorry=` |
| olean_count | 11 | `.ci/receipt/oleans.txt` 行数 |
| synced_at | 2026-12-29 | 最近一次业务值变化的运行日期（UTC） |
<!-- CI-STATUS-END -->

区块标记 `CI-STATUS-BEGIN`／`CI-STATUS-END` 和上表五个行名（`build_exit`、`test_exit`、`sorry_count`、`olean_count`、`synced_at`）是哨兵的机械解析依据：**不要改名、不要增删行、不要把单元格拆成多行**。

## 口径说明

- `build_exit`／`test_exit`／`sorry_count` 取自 `receipt.txt`，其正文形如 `RECEIPT build=0 test=0 sorry=0 leanVer=4.35.0 err=none`；`olean_count` 取 `oleans.txt` 的行数。
- 模块清单不在本表维护：`docs/MODULES.md` 由 `docs-module-map` 工作流自动生成，`docs-anchor-check` 在打 tag／发 Release 时校验它是否覆盖全部 `.lean` 模块。本表只留"条数"这一项数值。
- 本表建立时（2026-12-24）的取数依据：`main` 与标签 `0.1.3` 两处 `.ci/receipt/oleans.txt` 正文一致、共 9 行，内容指纹 `e445a68625b3a0fbc5604d2363eb18990aefc5990d490018690751f51df3b707`；`receipt.txt` 正文为 `RECEIPT build=0 test=0 sorry=0 leanVer=4.35.0 err=none`。此后数值由哨兵接管，本段仅作建表存档。
- 哨兵自身的运行回执：首次手动运行与后续多次运行均已为 success，可在 Actions 的 `ci-status-sentinel` 工作流页查看历次运行。
- `synced_at` 记的是**最近一次业务值（`build_exit`／`test_exit`／`sorry_count`／`olean_count`）发生变化的运行日期（UTC）**，不是最近一次哨兵运行的日期：四项业务值全部与台账一致时，哨兵不改写本文件，该值保持原样。所以它不是今天，并不代表哨兵没跑，只代表当天没有业务值变化；哨兵的运行记录在 Actions 的 `ci-status-sentinel` 工作流里查。
