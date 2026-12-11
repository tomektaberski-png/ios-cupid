import os
import re
import sys

target_dir = sys.argv[1] if len(sys.argv) > 1 else "."
exts = {".c", ".s", ".S", ".h"}
# Zamienia wylacznie instrukcje zapisu msr do fizycznego timera na nop
msr_re = re.compile(r"\bmsr\s+(?:cntp_ctl_el0|s3_3_c14_c2_1)\s*,\s*(?:x\d+|xzr)\b", re.IGNORECASE)

for root, dirs, files in os.walk(target_dir):
    dirs[:] = [d for d in dirs if d != ".git"]
    for name in files:
        if os.path.splitext(name)[1] not in exts:
            continue
        path = os.path.join(root, name)
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            src = f.read()
        patched, count = msr_re.subn("nop", src)
        if count > 0:
            with open(path, "w", encoding="utf-8") as f:
                f.write(patched)
            print(f"Patched {count}x msr CNTP_CTL_EL0 -> nop in: {path}")
