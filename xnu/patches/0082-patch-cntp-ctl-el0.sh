#!/usr/bin/env bash
set -euo pipefail

files=$(grep -rl "fiq_context_init\|CNTP_CTL_EL0\|cntp_ctl_el0" . 2>/dev/null || true)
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
try:
with open(path, "r", encoding="utf-8", errors="ignore") as fp:
    src = fp.read()
except OSError:
sys.exit(0)

orig = src
src = re.sub(r'(?im)\bmsr\s+cntp_ctl_el0\s*,\s*x\d+', 'nop', src)

if src != orig:
with open(path, "w", encoding="utf-8") as fp:
    fp.write(src)
print(f"0082: zmodyfikowano {path}")
PY
  ;;
esac
done
