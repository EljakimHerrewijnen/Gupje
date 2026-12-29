/*
 * ARMv7 AArch32 entry and state helpers.
 *
 * debugger_storage holds R0..R15 in 4-byte slots at 0x00..0x3c, followed
 * by a CPSR snapshot at 0x40. R15 records start. REST uses JUMP_ADDR at
 * 0x7fc. Only CPSR application flags (NZCVQ/GE) are restored.
 *
 * Entry needs one writable word below the incoming SP. debugger_stack must
 * be 8-byte aligned and provide room below it for the debugger's C stack.
 * Banked registers, processor mode, interrupt masks, CP15 and VFP state
 * remain outside this interface.
 */
    .arch armv7-a
    .syntax unified
    .arm

    .section .text.entry, "ax", %progbits
    .global start
    .type start, %function
start:
    push    {r12}
    ldr     r12, =debugger_storage
    stmia   r12, {r0-r11}
    add     r0, sp, #4
    str     r0, [r12, #0x34]
    str     lr, [r12, #0x38]
    adr     r0, start
    str     r0, [r12, #0x3c]
    mrs     r0, cpsr
    str     r0, [r12, #0x40]
    pop     {r0}
    str     r0, [r12, #0x30]

    ldr     sp, =debugger_stack
    mov     fp, sp
    b       debugger_main
    .size start, . - start
    .ltorg

    .text
    .global restore_and_jump
    .type restore_and_jump, %function
restore_and_jump:
    ldr     r12, =debugger_storage
    ldr     r0, [r12, #0x7fc]
    b       .Lrestore
    .size restore_and_jump, . - restore_and_jump

    .global restore_and_return
    .type restore_and_return, %function
restore_and_return:
    ldr     r12, =debugger_storage
    ldr     r0, [r12, #0x38]
.Lrestore:
    /* Stage R0..R12 and the destination on our stack. The final load can
     * then restore every register without writing to the target stack. */
    ldr     sp, =debugger_stack
    sub     sp, sp, #56
    str     r0, [sp, #0x34]
    ldr     r0, [r12, #0x40]
    msr     APSR_nzcvqg, r0
    ldmia   r12, {r0-r11}
    stmia   sp, {r0-r11}
    ldr     r0, [r12, #0x30]
    str     r0, [sp, #0x30]
    ldr     lr, [r12, #0x38]
    ldr     r0, [r12, #0x34]
    mov     r12, sp
    mov     sp, r0
    ldmia   r12, {r0-r12, pc}
    .size restore_and_return, . - restore_and_return

    .global sync_processor_state
    .type sync_processor_state, %function
sync_processor_state:
    /* Keep the debugger's SP, LR and flags while loading R0..R12. */
    ldr     r12, =debugger_storage
    ldmia   r12, {r0-r12}
    bx      lr
    .size sync_processor_state, . - sync_processor_state

    .global dump_special_regs
    .type dump_special_regs, %function
dump_special_regs:
    mrs     r0, cpsr
    ldr     r12, =debugger_storage
    str     r0, [r12, #0x40]
    bx      lr
    .size dump_special_regs, . - dump_special_regs

    .global write_special_regs
    .type write_special_regs, %function
write_special_regs:
    ldr     r12, =debugger_storage
    ldr     r0, [r12, #0x40]
    msr     APSR_nzcvqg, r0
    bx      lr
    .size write_special_regs, . - write_special_regs

    .global sync_debugger
    .type sync_debugger, %function
sync_debugger:
    bl      sync_processor_state
    b       .Lreenter
    .size sync_debugger, . - sync_debugger

    .global debugger_dump_special_regs
    .type debugger_dump_special_regs, %function
debugger_dump_special_regs:
    bl      dump_special_regs
    b       .Lreenter
    .size debugger_dump_special_regs, . - debugger_dump_special_regs

    .global debugger_sync_special_regs
    .type debugger_sync_special_regs, %function
debugger_sync_special_regs:
    bl      write_special_regs
.Lreenter:
    /* Abandon the previous C frame before entering debugger_main again. */
    ldr     sp, =debugger_stack
    b       debugger_main
    .size debugger_sync_special_regs, . - debugger_sync_special_regs
    .ltorg

    .section .note.GNU-stack, "", %progbits

