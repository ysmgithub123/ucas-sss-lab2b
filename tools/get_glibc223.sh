#!/usr/bin/env bash
# 准备 2B 环境：glibc 2.23（Ubuntu 16.04）+ magicheap 靶机
set -e
mkdir -p /root/glibc/2.23
cd /root/glibc

if [ ! -f 2.23/libc-2.23.so ]; then
  for v in 2.23-0ubuntu11.3 2.23-0ubuntu11.2 2.23-0ubuntu11.1 2.23-0ubuntu11 2.23-0ubuntu10; do
    url="http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6_${v}_amd64.deb"
    if curl -fsSL -o libc6.deb "$url"; then
      echo "downloaded $v"
      break
    fi
  done
  dpkg-deb -x libc6.deb rootfs
  cp rootfs/lib/x86_64-linux-gnu/libc-2.23.so 2.23/
  cp rootfs/lib/x86_64-linux-gnu/ld-2.23.so 2.23/
  cp rootfs/lib/x86_64-linux-gnu/libc-2.23.so 2.23/libc.so.6
  chmod +x 2.23/ld-2.23.so
fi
ls -l 2.23/
echo "--- version ---"
/root/glibc/2.23/libc-2.23.so 2>&1 | head -1
