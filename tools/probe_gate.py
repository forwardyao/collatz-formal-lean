# !/usr/bin/env python3
"""N3补 · 风险标记阈值闸门。

读取 tools/gen_modules.py --probe 的输出，按阈值判定：

    axiom 声明     必须 = 0   硬门
    unsafe 声明    必须 = 0   硬门
    native_decide  必须 = 0   硬门
    partial 定义   应为  0   软门（>0 仅告警，不判红，需在 PR 说明）

阈值改动须同时改本文件与 .github/workflows/probe.yml 的注释；二者以本文件为准。

用法：python3 tools/probe_gate.py
退出码：0 = 全绿；1 = 硬门超标或探针输出无法解析。
"""

import re
import subprocess
import sys

HARD = ("axiom 声明", "unsafe 声明", "native_decide")
SOFT = ("partial 定义",)
NEED = HARD + SOFT
ROW = re.compile(r"^\|\s*`([^`]+)`\s*\|\s*(\d+)\s*\|$")


def run_probe():
    return subprocess.run(
        [sys.executable, "tools/gen_modules.py", "--probe"],
        capture_output=True,
        text=True,
    )


def main():
    p = run_probe()
    out = p.stdout or ""
    sys.stdout.write(out)
    if out and not out.endswith("\n"):
        sys.stdout.write("\n")
    if p.returncode != 0:
        print("[GATE] 红：gen_modules.py --probe 执行失败（退出码 %d）" % p.returncode)
        if p.stderr:
            print(p.stderr)
        return 1

    counts = {}
    for line in out.splitlines():
        m = ROW.match(line.strip())
        if m:
            counts[m.group(1)] = int(m.group(2))

    missed = [k for k in NEED if k not in counts]
    print("")
    if missed:
        print("[GATE] 红：探针输出缺少字段 %s，无法判定（防止解析失效导致假绿）"
              % "、".join(missed))
        return 1

    bad = [k for k in HARD if counts[k] != 0]
    warn = [k for k in SOFT if counts[k] != 0]
    for k in bad:
        print("[GATE] 红：%s = %d，阈值 0" % (k, counts[k]))
    for k in warn:
        print("[GATE] 告警：%s = %d，阈值 0（软门，不判红；请在 PR 说明理由）"
              % (k, counts[k]))
    if bad:
        print("[GATE] 结论：不通过。")
        return 1
    total = sum(counts[k] for k in NEED)
    print("[GATE] 结论：通过（硬门三项均为 0，四项合计 %d）。" % total)
    return 0


if __name__ == "__main__":
    sys.exit(main())
