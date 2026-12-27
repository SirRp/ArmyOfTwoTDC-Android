.text
.align 2

.global FiberRegisterEntry
.type FiberRegisterEntry, %function

FiberRegisterEntry:
    // Mark test started.
    adrp x10, test_stage
    add x10, x10, :lo12:test_stage
    mov w11, #1
    str w11, [x10]

    // Load test value: 0x123456789ABCDEF0
    movz x9, #0xDEF0
    movk x9, #0x9ABC, lsl #16
    movk x9, #0x5678, lsl #32
    movk x9, #0x1234, lsl #48

    // Set x19-x29.
    mov x19, x9
    mov x20, x9
    mov x21, x9
    mov x22, x9
    mov x23, x9
    mov x24, x9
    mov x25, x9
    mov x26, x9
    mov x27, x9
    mov x28, x9
    mov x29, x9

    // Set d8-d15.
    fmov d8, x9
    fmov d9, x9
    fmov d10, x9
    fmov d11, x9
    fmov d12, x9
    fmov d13, x9
    fmov d14, x9
    fmov d15, x9

    // Save test context and return to main context.
    adrp x0, test_context
    add x0, x0, :lo12:test_context
    adrp x1, main_context
    add x1, x1, :lo12:main_context
    bl rex_fiber_switch

    // Recreate expected value after resuming.
    movz x9, #0xDEF0
    movk x9, #0x9ABC, lsl #16
    movk x9, #0x5678, lsl #32
    movk x9, #0x1234, lsl #48

    // Check x19-x29.
    cmp x19, x9
    b.ne .Lfailed
    cmp x20, x9
    b.ne .Lfailed
    cmp x21, x9
    b.ne .Lfailed
    cmp x22, x9
    b.ne .Lfailed
    cmp x23, x9
    b.ne .Lfailed
    cmp x24, x9
    b.ne .Lfailed
    cmp x25, x9
    b.ne .Lfailed
    cmp x26, x9
    b.ne .Lfailed
    cmp x27, x9
    b.ne .Lfailed
    cmp x28, x9
    b.ne .Lfailed
    cmp x29, x9
    b.ne .Lfailed

    // Check d8-d15.
    fmov x10, d8
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d9
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d10
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d11
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d12
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d13
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d14
    cmp x10, x9
    b.ne .Lfailed
    fmov x10, d15
    cmp x10, x9
    b.ne .Lfailed

    // Mark test passed.
    adrp x10, test_stage
    add x10, x10, :lo12:test_stage
    mov w11, #2
    str w11, [x10]
    b .Lreturn_main

.Lfailed:
    adrp x10, test_stage
    add x10, x10, :lo12:test_stage
    mov w11, #-1
    str w11, [x10]

.Lreturn_main:
    adrp x0, test_context
    add x0, x0, :lo12:test_context
    adrp x1, main_context
    add x1, x1, :lo12:main_context
    bl rex_fiber_switch

    brk #0

.size FiberRegisterEntry, .-FiberRegisterEntry

.section .note.GNU-stack,"",%progbits