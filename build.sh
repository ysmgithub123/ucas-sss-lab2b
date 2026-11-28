#!/usr/bin/env bash
# 编译自命题靶机 heapnote（glibc 2.27，带 tcache）
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/src/heapnote/heapnote.c"
OUT="$ROOT/ctf/heapnote/heapnote"
mkdir -p "$ROOT/ctf/heapnote"

DEV=/root/glibc/2.27-dev/usr/lib/x86_64-linux-gnu
LIBC=/root/glibc/2.27/libc.so.6

gcc -m64 -O0 -fno-stack-protector -fno-pie -no-pie -c "$SRC" -o /tmp/heapnote.o
gcc -nostartfiles -no-pie -o "$OUT" /tmp/heapnote.o \
    "$DEV/crt1.o" "$DEV/crti.o" "$DEV/crtn.o" \
    "$LIBC" "$DEV/libc_nonshared.a" \
    -L/usr/lib/gcc/x86_64-linux-gnu/11 -lgcc -lgcc_eh \
    -Wl,--dynamic-linker=/root/glibc/2.27/ld-2.27.so \
    -Wl,-rpath,/root/glibc/2.27

chmod +x "$OUT"
echo "built: $OUT"
file "$OUT"
python3 -c "from pwn import ELF;print(ELF('$OUT',checksec=False).checksec())"
