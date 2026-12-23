# !/usr/bin/env python3
"""扫描仓库内所有 .lean 源文件，产出三类结果。

默认（无参数）：
  1) docs/MODULES.md            —— 模块地图（模块 / 文件 / 行数 / 定理 / 定义 / 结构）
  2) README.md 的受管区块       —— 项目结构表 + 本地构建与测试命令
--probe：
  统计风险标记（axiom / partial / unsafe / native_decide）次数，输出到 stdout，不写文件
--check-anchors：
  校验 docs/MODULES.md 是否覆盖全部 .lean 模块，供 git tag 时使用

由 .github/workflows/ 下的 workflow 在 CI 中调用；本地也可跑：
  python3 tools/gen_modules.py
"""

import re
import sys
from pathlib import Path

OUT_MD = Path("docs/MODULES.md")
README = Path("README.md")
SKIP = {".git", ".lake", "build", "node_modules"}

BEGIN = "<!-- BEGIN AUTO-DOCS -->"
END = "<!-- END AUTO-DOCS -->"

DECL = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)*"
    r"(?:(?:private|protected|noncomputable|partial|unsafe)\s+)*"
    r"(theorem|lemma|def|abbrev|structure|inductive|class)\s+"
    r"([A-Za-z_][A-Za-z0-9_.'!?]*)"
)

PROBE = [
    ("axiom 声明", r"(?m)^\s*axiom\s"),
    ("partial 定义", r"\bpartial\s+(?:def|theorem)\b"),
    ("unsafe 声明", r"\bunsafe\s+(?:def|theorem|instance|axiom|abbrev)\b"),
    ("native_decide", r"\bnative_decide\b"),
]


def strip_comments(text):
    """去掉 Lean 的块注释、行注释与字符串字面量，只留代码。"""
    out = []
    i, n, depth = 0, len(text), 0
    while i < n:
        if depth > 0:
            if text.startswith("/-", i):
                depth += 1
                i += 2
            elif text.startswith("-/", i):
                depth -= 1
                i += 2
            else:
                i += 1
            continue
        if text.startswith("/-", i):
            depth = 1
            i += 2
            continue
        if text.startswith("--", i):
            j = text.find("\n", i)
            i = n if j < 0 else j
            continue
        if text[i] == '"':
            j = i + 1
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == '"':
                    j += 1
                    break
                j += 1
            i = j
            continue
        out.append(text[i])
        i += 1
    return "".join(out)


def head_note(lines):
    """取文件首段 /- ... -/ 注释里第一行非标题文字，作为模块自述。"""
    i = 0
    while i < len(lines) and not lines[i].strip():
        i += 1
    if i >= len(lines) or not lines[i].lstrip().startswith("/-"):
        return ""
    buf, depth, j = [], 0, i
    while j < len(lines):
        ln = lines[j]
        depth += ln.count("/-") - ln.count("-/")
        buf.append(ln)
        if depth <= 0:
            break
        j += 1
    txt = "\n".join(buf)
    txt = re.sub(r"^/\-+!?", "", txt)
    txt = re.sub(r"\-\/\s*$", "", txt)
    for ln in txt.splitlines():
        s = ln.strip()
        if not s or s.startswith("#"):
            continue
        return s
    return ""


def decls(lines):
    """抽出本文件全部声明名，按 定理 / 定义 / 结构 三类返回。"""
    th, df, st = [], [], []
    depth = 0
    for ln in lines:
        if depth > 0:
            depth += ln.count("/-") - ln.count("-/")
            continue
        k = ln.find("/-")
        s = ln[:k] if k >= 0 else ln
        if k >= 0:
            depth += ln.count("/-") - ln.count("-/")
        s = re.sub(r"--.*$", "", s)
        m = DECL.match(s)
        if not m:
            continue
        kw, nm = m.group(1), m.group(2)
        if kw in ("theorem", "lemma"):
            th.append(nm)
        elif kw in ("def", "abbrev"):
            df.append(nm)
        else:
            st.append(nm)
    return th, df, st


def lean_files():
    return [p for p in sorted(Path(".").rglob("*.lean")) if not (set(p.parts) & SKIP)]


def collect(files):
    rows = []
    for p in files:
        text = p.read_text(encoding="utf-8", errors="replace")
        lines = text.splitlines()
        th, df, st = decls(lines)
        rows.append((p.stem, p.as_posix(), len(lines), th, df, st, head_note(lines)))
    return rows


def read_lean_version():
    p = Path("lean-toolchain")
    if p.exists():
        return p.read_text(encoding="utf-8", errors="replace").strip()
    return ""


def lake_targets():
    """返回 None 表示没有 lakefile；返回 [] 表示有 lakefile 但没有可执行 target。"""
    p = Path("lakefile.toml")
    if p.exists():
        txt = p.read_text(encoding="utf-8", errors="replace")
        names = []
        for m in re.finditer(r"\[\[\s*lean_(exe|lib)\s*\]\]", txt):
            seg = txt[m.end():]
            nxt = re.search(r"\[\[", seg)
            if nxt:
                seg = seg[: nxt.start()]
            nm = re.search(r'name\s*=\s*"([^"]+)"', seg)
            if nm and m.group(1) == "exe":
                names.append(nm.group(1))
        return names
    p = Path("lakefile.lean")
    if p.exists():
        txt = p.read_text(encoding="utf-8", errors="replace")
        return re.findall(r"lean_exe\s+`?([A-Za-z_][A-Za-z0-9_]*)", txt)
    return None


def write_md(rows):
    tot_t = sum(len(r[3]) for r in rows)
    tot_d = sum(len(r[4]) for r in rows)
    tot_s = sum(len(r[5]) for r in rows)

    out = []
    out.append("# Collatz 形式化库 · 模块地图")
    out.append("")
    out.append("> 本文件由 CI 自动生成（`.github/workflows/docs.yml`），请勿手工编辑。")
    out.append("> 单一事实来源是 `.lean` 源码：新增模块、改名或增删声明后，CI 会重新生成本文件。")
    out.append("")
    out.append(
        "共 %d 个模块，定理/引理 %d 条、定义 %d 条、结构/归纳类型 %d 条。"
        % (len(rows), tot_t, tot_d, tot_s)
    )
    out.append("")
    out.append("| 模块 | 文件 | 行数 | 定理 | 定义 | 结构 | 自述 |")
    out.append("| --- | --- | --- | --- | --- | --- | --- |")
    for mod, rel, n, th, df, st, head in rows:
        h = (head or "（源码未写模块注释）").replace("|", "\\|")
        out.append(
            "| %s | `%s` | %d | %d | %d | %d | %s |"
            % (mod, rel, n, len(th), len(df), len(st), h)
        )
    out.append("")
    out.append("---")
    out.append("")

    for mod, rel, n, th, df, st, head in rows:
        out.append("## %s（`%s`，%d 行）" % (mod, rel, n))
        out.append("")
        if head:
            out.append("> %s" % head)
            out.append("")
        if th:
            out.append("**定理 / 引理（%d）**：%s" % (len(th), "、".join("`%s`" % x for x in th)))
            out.append("")
        if df:
            out.append("**定义 / 缩写（%d）**：%s" % (len(df), "、".join("`%s`" % x for x in df)))
            out.append("")
        if st:
            out.append("**结构 / 归纳类型（%d）**：%s" % (len(st), "、".join("`%s`" % x for x in st)))
            out.append("")
        if not (th or df or st):
            out.append("（本文件未检出声明）")
            out.append("")

    OUT_MD.parent.mkdir(parents=True, exist_ok=True)
    OUT_MD.write_text("\n".join(out) + "\n", encoding="utf-8")
    return len(out)


def readme_block(rows, ver, targets):
    L = []
    L.append(BEGIN)
    L.append("## 项目结构")
    L.append("")
    L.append("| 模块 | 文件 | 行数 | 定理 | 定义 | 结构 |")
    L.append("| --- | --- | --- | --- | --- | --- |")
    for mod, rel, n, th, df, st, head in rows:
        L.append(
            "| %s | `%s` | %d | %d | %d | %d |"
            % (mod, rel, n, len(th), len(df), len(st))
        )
    L.append("")
    L.append("完整的模块地图（含全部定理名与模块自述）见 [`docs/MODULES.md`](docs/MODULES.md)。")
    L.append("")
    L.append("## 本地构建与测试")
    L.append("")
    if ver:
        L.append("- Lean 版本：`%s`（见 [`lean-toolchain`](lean-toolchain)）" % ver)
    else:
        L.append("- Lean 版本：见 `lean-toolchain`（未读到该文件）")
    if targets is None:
        L.append("- 构建与测试：仓库内未检测到 `lakefile.toml` / `lakefile.lean`，方式待确认")
    else:
        L.append("- 构建：`lake build`")
        if targets:
            L.append(
                "- 可执行目标（读自 lakefile）：%s"
                % "、".join("`lake exe %s`" % t for t in targets)
            )
        else:
            L.append(
                "- 测试：lakefile 中未定义可执行 target，以 CI 自检（build / sorry / 公理审计）为准"
            )
    L.append("")
    L.append("CI 在每次推送时对账 `build=0 / test=0 / sorry=0`。")
    L.append("")
    L.append("> 本区块由 CI 自动生成，请勿手工编辑；如需调整请改 `tools/gen_modules.py`。")
    L.append(END)
    return "\n".join(L)


def update_readme(block):
    """受管区块替换；无标记则在末尾追加。返回动作说明。"""
    if README.exists():
        text = README.read_text(encoding="utf-8", errors="replace")
    else:
        text = "# collatz-formal-lean\n"
        action = "新建 README.md"
    if BEGIN in text and END in text:
        i = text.index(BEGIN)
        j = text.index(END) + len(END)
        new = text[:i] + block + text[j:]
        action = "替换受管区块"
    else:
        sep = "" if text.endswith("\n") else "\n"
        new = text + sep + "\n" + block + "\n"
        action = "末尾追加受管区块"
    README.write_text(new, encoding="utf-8")
    return action


def do_probe(files):
    print("## N3补 · 风险标记计数（只观察，不判红）")
    print("")
    print("| 标记 | 次数 |")
    print("| --- | --- |")
    total = 0
    for label, pat in PROBE:
        c = 0
        for p in files:
            code = strip_comments(p.read_text(encoding="utf-8", errors="replace"))
            c += len(re.findall(pat, code))
        total += c
        print("| `%s` | %d |" % (label, c))
    print("| **合计** | **%d** |" % total)
    print("")
    print("扫描范围：%d 个 .lean 文件（已剔除注释与字符串字面量）。" % len(files))
    print("")
    print("本步骤只观察、不判红：计数无论为多少都不会让 CI 失败。")
    return 0


def do_check(files):
    if not OUT_MD.exists():
        print("未找到 docs/MODULES.md，请先运行 docs-module-map workflow。", file=sys.stderr)
        return 1
    text = OUT_MD.read_text(encoding="utf-8", errors="replace")
    missing = [p.as_posix() for p in files if ("## %s（" % p.stem) not in text]
    if missing:
        print("以下模块在 docs/MODULES.md 中缺少小节：", file=sys.stderr)
        for x in missing:
            print("  - " + x, file=sys.stderr)
        return 1
    print("锚点校验通过：%d 个模块均有对应小节。" % len(files))
    for p in files:
        print("  - docs/MODULES.md#%s" % p.stem)
    return 0


def main():
    args = sys.argv[1:]
    files = lean_files()
    if not files:
        print("未找到任何 .lean 文件", file=sys.stderr)
        return 1

    if "--probe" in args:
        return do_probe(files)
    if "--check-anchors" in args:
        return do_check(files)

    rows = collect(files)
    n_lines = write_md(rows)
    block = readme_block(rows, read_lean_version(), lake_targets())
    action = update_readme(block)

    print("docs/MODULES.md：%d 个模块，%d 行" % (len(rows), n_lines), file=sys.stderr)
    print("README.md：%s" % action, file=sys.stderr)
    return 0


sys.exit(main())
