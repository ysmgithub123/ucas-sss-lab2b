# 实验 2B：堆内存溢出的利用（glibc ptmalloc2）

本实验包含两部分：

1. **复现题**：CTF-wiki 的 Unsorted Bin Attack —— HITCON Training lab14 *magic heap*
   （`ctf/magicheap`，glibc 2.23）；
2. **自命题**：`heapnote` —— UAF + tcache double free 打 `__free_hook`
   （`src/heapnote` 源码、`ctf/heapnote` 靶机，glibc 2.27）。

## 目录结构

```
src/heapnote/heapnote.c     自命题源码（漏洞点在 del_note 不置 NULL）
ctf/magicheap/              复现题靶机 + 源码 + flag
ctf/heapnote/               自命题靶机 + flag
exploit/                    两个利用脚本
tools/                      取 libc、打补丁、取证脚本
build.sh                    编译自命题靶机（需要 glibc 2.27）
demo.sh                     演示脚本（录屏用）
docs/evidence.txt           环境、checksec、关键函数、运行结果
```

## 环境准备

宿主 gcc 11 生成的程序依赖 `GLIBC_2.34`，无法在 2.23/2.27 下运行，
因此需要准备两套旧版 glibc 并用它们重新链接：

```bash
bash tools/get_glibc223.sh     # 2.23 运行库（/root/glibc/2.23）
bash tools/get_glibc227.sh     # 2.27 运行库 + 开发文件（/root/glibc/2.27）
bash tools/get_magicheap.sh    # 下载 magicheap 并 patchelf 到 2.23
bash build.sh                  # 用 2.27 的 crt/libc 编译 heapnote
```

`patch_bins.sh` 用于在换机器后重新把二进制指向本地 libc。

## 运行

```bash
cd exploit
python3 exp_unsorted_bin_magicheap.py --demo   # 复现题：输出 flag
python3 exp_heapnote.py --demo                 # 自命题：拿到 shell
```

## 自命题说明（heapnote）

- **类型**：堆题（UAF + Double Free），glibc 2.27，Partial RELRO / No canary / NX / No PIE。
- **功能**：笔记管理器，add / edit / free / show，最多 16 条。
- **漏洞**：`del_note()` 释放后不把 `notes[idx]` 置 NULL、也不清 `sizes[idx]`，
  于是 free 之后仍可 show/edit（UAF），并可重复 free（double free）。
- **预期解**：
  1. 0x500 的 chunk 绕过 tcache 进 unsorted bin，UAF show 泄露 `main_arena+0x60` → libc 基址；
  2. 0x30 的 chunk 连续 free 两次，UAF 改写 tcache 的 next 指向 `__free_hook`；
  3. 两次 malloc 后拿到 `__free_hook` 处的 chunk，写入 `system`；
  4. 申请内容为 `/bin/sh` 的 chunk 并 free，触发 `system("/bin/sh")`。
- **考点**：UAF、double free、tcache 机制、unsorted bin 泄露、hook 劫持。

## 备注

- 复现题为什么必须用 2.23：`bck->fd != victim` 的校验是 glibc 2.29 才加入的，
  2.29 之后 Unsorted Bin Attack 会直接 `malloc_printerr`。
- 自命题为什么用 2.27：tcache 在 2.27 还没有 double free 检测，也没有 safe-linking，
  是最适合考察 tcache 基本机制的一档；2.29+ 需要清 key，2.32+ 还要处理 safe-linking。
