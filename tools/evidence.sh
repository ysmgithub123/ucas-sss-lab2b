#!/usr/bin/env bash
# 收集 2B 报告用证据
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
OUT="$ROOT/evidence.txt"
: > "$OUT"

{
echo "############ 1. 环境 ############"
ldd --version | head -1
python3 -c "import pwnlib; print('pwntools', pwnlib.version)"
gcc --version | head -1
echo "2.23: $(/root/glibc/2.23/ld-2.23.so --version 2>/dev/null | head -1)"
echo "2.27: $(/root/glibc/2.27/ld-2.27.so --version 2>/dev/null | head -1)"

echo
echo "############ 2. checksec ############"
python3 - <<'EOF'
from pwn import ELF
for f in ['ctf/magicheap/magicheap', 'ctf/heapnote/heapnote']:
    print('---', f)
    print(ELF(f, checksec=False).checksec())
EOF

echo
echo "############ 3. magicheap 关键信息 ############"
python3 - <<'EOF'
from pwn import ELF
e = ELF('ctf/magicheap/magicheap', checksec=False)
for s in ['magic', 'main', 'l33t', 'heaparray']:
    print('%-10s %#x' % (s, e.sym[s]))
EOF
echo '--- l33t ---'
objdump -d -M intel ctf/magicheap/magicheap | sed -n '/<l33t>:/,/^$/p'

echo
echo "############ 4. heapnote 关键信息 ############"
python3 - <<'EOF'
from pwn import ELF
e = ELF('ctf/heapnote/heapnote', checksec=False)
print('notes = %#x  sizes = %#x' % (e.sym['notes'], e.sym['sizes']))
libc = ELF('/root/glibc/2.27/libc.so.6', checksec=False)
for s in ['system', '__free_hook', '__malloc_hook']:
    print('libc %-14s %#x' % (s, libc.sym[s]))
EOF
echo '--- del_note ---'
objdump -d -M intel ctf/heapnote/heapnote | sed -n '/<del_note>:/,/^$/p'

echo
echo "############ 5. 运行结果 ############"
cd exploit
for f in exp_unsorted_bin_magicheap.py exp_heapnote.py; do
  echo "===== $f"
  timeout 60 python3 "$f" --demo 2>&1 | sed -n '/FLAG/,$p'
  echo
done
} >> "$OUT" 2>&1
echo "written: $OUT"
