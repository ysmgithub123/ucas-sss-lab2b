#!/usr/bin/env bash
# 准备 glibc 2.27（Ubuntu 18.04 bionic）运行库与开发文件
set -e
mkdir -p /root/glibc/2.27 /root/glibc/2.27-dev
cd /root/glibc

if [ ! -f 2.27/libc-2.27.so ]; then
  curl -fsSL -o libc6-227.deb http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6_2.27-3ubuntu1_amd64.deb
  dpkg-deb -x libc6-227.deb rootfs227
  cp rootfs227/lib/x86_64-linux-gnu/libc-2.27.so 2.27/
  cp rootfs227/lib/x86_64-linux-gnu/ld-2.27.so 2.27/
  cp rootfs227/lib/x86_64-linux-gnu/libc-2.27.so 2.27/libc.so.6
  chmod +x 2.27/ld-2.27.so
fi

if [ ! -d 2.27-dev/usr/lib/x86_64-linux-gnu ]; then
  curl -fsSL -o libc6-dev-227.deb http://archive.ubuntu.com/ubuntu/pool/main/g/glibc/libc6-dev_2.27-3ubuntu1_amd64.deb
  dpkg-deb -x libc6-dev-227.deb 2.27-dev
fi

ls -l 2.27/
ls 2.27-dev/usr/lib/x86_64-linux-gnu/ | head -5
