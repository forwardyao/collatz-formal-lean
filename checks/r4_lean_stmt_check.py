#!/usr/bin/env python3
"""R4 起草期口径自检：只验「将要写进 Lean 的陈述」是否为真，不验 Lean 证明。

与整数口径核验的区别：这里刻意用 **自然数截断减法**
（Python 的 max(a-b,0) 模拟 Lean 的 Nat 减法），因为 Lean 里写出来的公式
就是截断语义；整数口径下同一等价式可能不成立。若截断口径下等价式仍成立，
才能把该式原样送进 Lean。

检验项（与 Collatz/R2Seg.lean 的定理一一对应）：
  T0  v2 (3^s·m − 1) ≥ 1            —— 对应 v2_pos_of_three_pow 前提，段末值确为偶
  T1  t = 2^v · D 且 D 为奇数        —— 对应 Dseg_mul / Dseg_odd
  T2  (A) D < 2^s·m − 1 ↔ m*(2^{s+v} − 3^s) > 2^v − 1   （两侧皆 Nat 截断）
  T3  (C-刻画) v = 1 ↔ (s 偶 ∧ m≡3 mod4) ∨ (s 奇 ∧ m≡1 mod4)
  T4  (C-上升) s ≥ 2 ∧ v = 1 → D > 2^s·m − 1
  T5  辅助幂不等式 2^(s+1) ≤ 3^s（s ≥ 2）
范围写死、不随机：s = 1..14，奇 m < 8000。

运行方式：python3 checks/r4_lean_stmt_check.py
全部通过时末行打印 RESULT=PASS 并以退出码 0 结束；任一项违例则打印 RESULT=FAIL
并以退出码 1 结束。
"""
import sys

FAIL = 0


def note(ok, label, detail=""):
    global FAIL
    tag = "OK  " if ok else "FAIL"
    if not ok:
        FAIL += 1
    print(f"[{tag}] {label}" + (f"  {detail}" if detail else ""))


def v2(x):
    assert x > 0
    c = 0
    while x % 2 == 0:
        x //= 2
        c += 1
    return c


def nat_sub(a, b):
    """Lean 的 Nat 减法：负值截断为 0。"""
    return a - b if a > b else 0


S_MAX, M_MAX = 14, 8000

cnt = 0
bad = {k: [] for k in ("T0", "T1", "T2", "T3", "T4")}
cnt_v1 = 0
cnt_desc = 0

for s in range(1, S_MAX + 1):
    ps = 3 ** s
    for m in range(1, M_MAX, 2):
        cnt += 1
        n = (2 ** s) * m - 1          # 段起点，奇
        t = ps * m - 1                # 段末偶值 3^s·m − 1
        v = v2(t)
        D = t >> v                    # Dseg s m

        if v < 1:
            bad["T0"].append((s, m))
        if t != (2 ** v) * D or D % 2 != 1:
            bad["T1"].append((s, m))

        lhs = D < n
        rhs = nat_sub(m * nat_sub(2 ** (s + v), ps), 0) > nat_sub(2 ** v, 1)
        if lhs != rhs:
            bad["T2"].append((s, m, D, n, v))
        if lhs:
            cnt_desc += 1

        if v == 1:
            cnt_v1 += 1
            cond = (s % 2 == 0 and m % 4 == 3) or (s % 2 == 1 and m % 4 == 1)
            if not cond:
                bad["T3"].append((s, m, "v=1 but mod4 mismatch"))
        else:
            cond = (s % 2 == 0 and m % 4 == 3) or (s % 2 == 1 and m % 4 == 1)
            if cond:
                bad["T3"].append((s, m, "mod4 holds but v!=1"))

        if s >= 2 and v == 1 and not (D > n):
            bad["T4"].append((s, m, D, n))

note(not bad["T0"], "T0 段末偶值的 v2 ≥ 1", f"cases={cnt}违例={len(bad['T0'])}")
note(not bad["T1"], "T1 t = 2^v·D 且 D 奇", f"违例={len(bad['T1'])}")
note(not bad["T2"], "T2 (A) Nat 截断口径等价", f"降例={cnt_desc} 违例={len(bad['T2'])}")
note(not bad["T3"], "T3 (C) v=1 的 mod 4 刻画", f"v=1 例数={cnt_v1} 违例={len(bad['T3'])}")
note(not bad["T4"], "T4 (C) s≥2∧v=1 严格上升", f"违例={len(bad['T4'])}")

bad5 = [s for s in range(2, 30) if not (2 ** (s + 1) <= 3 ** s)]
note(not bad5, "T5 幂不等式 2^(s+1) ≤ 3^s (s≥2)", f"s=2..29 违例={bad5}")

# 边界补测：m=1 与 s 小的边角，确认 Lean 里要写的前提不多不少
edge = []
for s in (1, 2, 3, 4):
    m = 1
    t = 3 ** s * m - 1
    v = v2(t)
    D = t >> v
    n = 2 ** s * m - 1
    edge.append((s, m, v, D, n, D < n))
print("\n边界样本（s, m, v, D, n, D<n）：")
for e in edge:
    print("  ", e)

for k, vs in bad.items():
    if vs:
        print(f"\n{ k } 前 5 违例：{vs[:5]}")

print(f"\n总例数={cnt}  降例={cnt_desc}  v=1 例={cnt_v1}")
print("RESULT=" + ("PASS" if FAIL == 0 else "FAIL"))
sys.exit(0 if FAIL == 0 else 1)
