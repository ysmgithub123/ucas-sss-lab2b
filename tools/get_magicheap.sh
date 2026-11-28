#!/usr/bin/env bash
# 下载中级/复现用的靶机二进制（HITCON Training lab14 magic heap），并指向 glibc 2.23
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
mkdir -p ctf/magicheap
cd ctf/magicheap || exit 1

if [ ! -f magicheap ]; then
  URL="https://raw.githubusercontent.com/ctf-wiki/ctf-challenges/master/pwn/linux/user-mode/heap/unsorted_bin_attack/hitcontraining_lab14"
  curl -fsSL -o magicheap "$URL/magicheap" || wget -q -O magicheap "$URL/magicheap"
  curl -fsSL -o magicheap.c "$URL/magicheap.c" || true
  chmod +x magicheap
fi

patchelf --set-interpreter /root/glibc/2.23/ld-2.23.so \
         --set-rpath /root/glibc/2.23 \
         magicheap

ls -l magicheap
file magicheap
python3 -c "from pwn import ELF; print(ELF('magicheap', checksec=False).checksec())"
