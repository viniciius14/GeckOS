/* --------------- Includes ---------------- */

#include "kernel.h"

/* ---------------- Defines ---------------- */

#ifdef GRUB
#define KERNEL_ARGS Uint magic, MultiBootInfo *mbi
#else
#define KERNEL_ARGS void
#endif

/* ---------- Function Prototypes ---------- */

void KernelMain(KERNEL_ARGS);

/* ----------- Global Variables ------------ */

/* None */

/* -------- Function Implementations ------- */

NORETURN void KernelMain(KERNEL_ARGS) {
    CLI();
    PrintString("Hello from " KERNEL_NAME "!\n");

    InitGdt();
    InitIdt();
    InitPic();

#ifdef GRUB
    (void)magic;
    InitMemory(mbi);
#endif

    InitPit(10);
    InitKeyboard();

    STI();

    for (;;) {
    }
}

NORETURN void KernelPanic(const Char *format, ...) {
    PrintString("\n!!! KERNEL PANIC !!!\n");

    VA_LIST args;
    VA_START(args, format);

    VarArgPrint(format, args);

    VA_END(args);

    while (TRUE) {
        ASM("hlt");
    }
}
