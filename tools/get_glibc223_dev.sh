#!/usr/bin/env bash
# 准备 glibc 2.23 的开发文件（crt1.o、libc_nonshared.a 等），用于编译 2.23 下运行的靶机
set -e
cd /root/glibc
if [ ! -d 2.23-dev ]; then
  for v in 2.23-0ubuntu11.3 2.23-0ubuntu11.2 2.23-0ubuntu10; do
    url="http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6-dev_${v}_amd64.deb"
    if curl -fsSL -o libc6-dev.deb "$url"; then echo "got dev $v"; break; fi
  done
  mkdir -p 2.23-dev
  dpkg-deb -x libc6-dev.deb 2.23-dev
fi
ls /root/glibc/2.23-dev/usr/lib/x86_64-linux-gnu/ | head -20

echo "=== smoke test: build hello with 2.23 crt ==="
cd /tmp
cat > hello.c <<'EOF'
#include <stdio.h>
int main(void) { puts("hello 2.23"); return 0; }
EOF
DEV=/root/glibc/2.23-dev/usr/lib/x86_64-linux-gnu
INC=/root/glibc/2.23-dev/usr/include
gcc -m64 -O0 -fno-stack-protector -no-pie -fno-pie -c hello.c -o hello.o
gcc -no-pie -o hello223 hello.o \
    "$DEV/crt1.o" "$DEV/crti.o" "$DEV/crtn.o" \
    -L"$DEV" -L/usr/lib/gcc/x86_64-linux-gnu/11 \
    -lc -lgcc -lgcc_eh \
    -Wl,--dynamic-linker=/root/glibc/2.23/ld-2.23.so -Wl,-rpath,/root/glibc/2.23 2>&1 | head -10
./hello223
