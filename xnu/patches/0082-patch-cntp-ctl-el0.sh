#!/usr/bin/env bash
set -euo pipefail

# Szukamy plików zawierających fiq_context_init lub CNTP_CTL_EL0
files=$(grep -rl "fiq_context_init\|CNTP_CTL_EL0" . 2>/dev/null || true)
if [ -z "$files" ]; then
echo "0082: brak dopasowan dla fiq_context_init / CNTP_CTL_EL0"
exit 0
fi

for f in $files; do
case "$f" in
*.c|*.s|*.S|*.h)
  echo "0082: sprawdzam $f"
  python3 - "$f" << 'PY'
import sys, re

path = sys.argv[1]
with open(path, "r", encoding="utf-8", errors="ignore") as fp:
src = fp.read()

orig = src
# Zamiana instrukcji MSR do CNTP_CTL_EL0 w inline asm lub plikach .s na nop
src = re.sub(r'(?i)\bmsr\s+cntp_ctl_el0\s*,\s*x\d+', 'nop', src)
# Zamiana w kodowaniu systemowym AArch64 dla CNTP_CTL_EL0 (op0=3, op1=3, CRn=14, CRm=2, op2=1 -> s3_3_c14_c2_1)
src = re.sub(r'(?i)\bs3_3_c14_c2_1\b', 'xzr', src)

if src != orig:
with open(path, "w", encoding="utf-8") as fp:
    fp.write(src)
print(f"0082: zmodyfikowano {path}")
PY
  ;;
esac
done
