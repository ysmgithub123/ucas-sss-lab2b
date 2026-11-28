#!/usr/bin/env bash
# 演示脚本：2B 的两个利用，供录屏使用
cd "$(dirname "$0")" || exit 1
AUTO=0
[ "$1" = "--auto" ] && AUTO=1

step() {
  echo
  echo "=================================================================="
  echo "  $1"
  echo "=================================================================="
  if [ $AUTO -eq 0 ]; then read -r -p "按回车继续..." _; fi
}

run() {
  echo "\$ $*"
  "$@"
  echo
}

step "0. 环境：2.23 / 2.27 两套 libc"
run bash -c 'ldd --version | head -1; /root/glibc/2.23/ld-2.23.so --version | head -1; /root/glibc/2.27/ld-2.27.so --version | head -1'

step "1. checksec：复现题 magicheap 与自命题 heapnote"
run bash -c 'python3 -c "
from pwn import ELF
for f in [\"ctf/magicheap/magicheap\", \"ctf/heapnote/heapnote\"]:
    print(\"---\", f); print(ELF(f, checksec=False).checksec())
"'

step "2. 复现：Unsorted Bin Attack（HITCON Training lab14 magic heap）"
run python3 exploit/exp_unsorted_bin_magicheap.py --demo

step "3. 自命题：heapnote（UAF + tcache double free -> __free_hook）"
run python3 exploit/exp_heapnote.py --demo

echo "演示结束。"
