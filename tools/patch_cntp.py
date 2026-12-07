import glob
import re

for ext in ("*.c", "*.s", "*.S", "*.h"):
for path in glob.glob(f"**/{ext}", recursive=True):
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            s = f.read()
    except OSError:
        continue
    if "cntp_ctl_el0" in s.lower() or "s3_3_c14_c2_1" in s.lower():
        ns = re.sub(r"(?im)^([^\r\n]*\bmsr\s+cntp_ctl_el0\s*,\s*x\d+.*)$", r"// \1", s)
        ns = re.sub(r"(?im)\bs3_3_c14_c2_1\b", "xzr", ns)
        if ns != s:
            with open(path, "w", encoding="utf-8") as f:
                f.write(ns)
            print("Patched CNTP_CTL_EL0 in:", path)
