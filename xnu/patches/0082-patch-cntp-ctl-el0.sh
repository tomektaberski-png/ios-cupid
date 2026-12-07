#!/usr/bin/env python3
import os
import re

exts = {".c", ".s", ".S", ".h"}
for root, _, files in os.walk("."):
for name in files:
    if os.path.splitext(name)[1] not in exts:
        continue
    path = os.path.join(root, name)
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as fp:
            src = fp.read()
    except OSError:
        continue
    if "cntp_ctl_el0" in src.lower():
        print(f"0082: sprawdzam {path}")
        patched = re.sub(r"(?im)\bmsr\s+cntp_ctl_el0\s*,\s*x\d+", "nop", src)
        if patched != src:
            with open(path, "w", encoding="utf-8") as fp:
                fp.write(patched)
            print(f"0082: zmodyfikowano {path}")
