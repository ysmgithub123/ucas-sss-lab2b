#!/usr/bin/env bash
# 把两个靶机的解释器指向本地旧版 libc（换机器后执行）
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

patchelf --set-interpreter /root/glibc/2.23/ld-2.23.so \
         --set-rpath /root/glibc/2.23 \
         "$ROOT/ctf/magicheap/magicheap"

patchelf --set-interpreter /root/glibc/2.27/ld-2.27.so \
         --set-rpath /root/glibc/2.27 \
         "$ROOT/ctf/heapnote/heapnote"

echo "patched:"
file "$ROOT/ctf/magicheap/magicheap" "$ROOT/ctf/heapnote/heapnote"
