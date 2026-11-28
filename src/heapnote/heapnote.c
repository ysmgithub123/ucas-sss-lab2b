/*
 * heapnote —— 实验 2B 自命题：UAF + Double Free 的堆题
 *
 * 编译（glibc 2.23）：见 build.sh，等价于
 *   gcc -O0 -fno-stack-protector -no-pie heapnote.c ... (2.23 的 crt 与 libc)
 *
 * 程序功能：笔记管理器，最多 16 条。
 *   1. add  ：按给定大小 malloc，读入内容
 *   2. edit ：按原有大小重新读入内容
 *   3. free ：释放
 *   4. show ：输出内容
 *   5. exit
 *
 * 漏洞点：
 *   del_note() 释放后既不把 notes[idx] 置 NULL，也不清 sizes[idx]，
 *   因此 edit/show 在 free 之后仍然可用 —— 即 Use-After-Free；
 *   同时可以连续 free 同一个 index —— 即 Double Free。
 *   在 glibc 2.23（无 tcache、无 safe-linking）下，这足以完成
 *   unsorted bin 泄露 + fastbin dup 写 __malloc_hook。
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define MAX_NOTE 16

static char *notes[MAX_NOTE];
static size_t sizes[MAX_NOTE];

static void banner(void)
{
    puts("==================================");
    puts("        heapnote by ysm           ");
    puts("==================================");
    puts(" 1. add note");
    puts(" 2. edit note");
    puts(" 3. free note");
    puts(" 4. show note");
    puts(" 5. exit");
    puts("==================================");
}

static int read_int(const char *prompt)
{
    char buf[16];
    ssize_t n;
    write(1, prompt, strlen(prompt));
    n = read(0, buf, sizeof(buf) - 1);
    if (n <= 0)
        exit(0);
    buf[n] = '\0';
    return atoi(buf);
}

static void add_note(void)
{
    int idx = read_int("Index: ");
    int size;

    if (idx < 0 || idx >= MAX_NOTE) {
        puts("Out of bound!");
        return;
    }
    if (notes[idx] != NULL) {
        puts("Note already exists!");
        return;
    }
    size = read_int("Size: ");
    if (size <= 0 || size > 0x1000) {
        puts("Invalid size!");
        return;
    }
    notes[idx] = (char *)malloc((size_t)size);
    sizes[idx] = (size_t)size;
    write(1, "Content: ", 9);
    if (read(0, notes[idx], (size_t)size) < 0)
        exit(0);
    puts("Done!");
}

static void edit_note(void)
{
    int idx = read_int("Index: ");

    if (idx < 0 || idx >= MAX_NOTE) {
        puts("Out of bound!");
        return;
    }
    if (notes[idx] == NULL) {          /* free 之后这里判断不到，指针仍是旧的 */
        puts("No such note!");
        return;
    }
    write(1, "Content: ", 9);
    read(0, notes[idx], sizes[idx]);   /* sizes[idx] 也没清零，可以写回已释放的 chunk */
    puts("Done!");
}

static void del_note(void)
{
    int idx = read_int("Index: ");

    if (idx < 0 || idx >= MAX_NOTE) {
        puts("Out of bound!");
        return;
    }
    if (notes[idx] == NULL) {
        puts("No such note!");
        return;
    }
    free(notes[idx]);
    /* 漏洞：这里本应有 notes[idx] = NULL; sizes[idx] = 0; */
    puts("Done!");
}

static void show_note(void)
{
    int idx = read_int("Index: ");

    if (idx < 0 || idx >= MAX_NOTE) {
        puts("Out of bound!");
        return;
    }
    if (notes[idx] == NULL) {
        puts("No such note!");
        return;
    }
    write(1, notes[idx], sizes[idx]);  /* UAF 读：可以读出 freed chunk 的 fd/bk */
    puts("");
}

int main(void)
{
    int choice;

    setvbuf(stdout, NULL, _IONBF, 0);
    setvbuf(stdin, NULL, _IONBF, 0);

    banner();
    while (1) {
        choice = read_int("Your choice: ");
        switch (choice) {
        case 1: add_note(); break;
        case 2: edit_note(); break;
        case 3: del_note(); break;
        case 4: show_note(); break;
        case 5: puts("Bye!"); return 0;
        default: puts("Invalid choice!"); break;
        }
    }
    return 0;
}
