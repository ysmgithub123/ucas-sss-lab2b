#!/usr/bin/env bash
# build_223.sh <源文件> <输出>：用 glibc 2.23 的 crt/libc 编译 64 位程序
set -e
SRC="$1"
OUT="$2"
DEV=/root/glibc/2.23-dev/usr/lib/x86_64-linux-gnu
LIBC=/root/glibc/2.23/libc.so.6

gcc -m64 -O0 -fno-stack-protector -fno-pie -no-pie -c "$SRC" -o /tmp/_obj_223.o
gcc -nostartfiles -no-pie -o "$OUT" /tmp/_obj_223.o \
    "$DEV/crt1.o" "$DEV/crti.o" "$DEV/crtn.o" \
    "$LIBC" "$DEV/libc_nonshared.a" \
    -L/usr/lib/gcc/x86_64-linux-gnu/11 -lgcc -lgcc_eh \
    -Wl,--dynamic-linker=/root/glibc/2.23/ld-2.23.so \
    -Wl,-rpath,/root/glibc/2.23 \
    -Wl,-z,now
echo "built: $OUT"
file "$OUT"
