/* Authors: Esat Mert Sayici, Ibrahim Anapali */

    .syntax unified
    .cpu cortex-m4
    .thumb

    .text
    .global AssemblyCode
    .type   AssemblyCode, %function

AssemblyCode:
    push    {r4-r11, lr}

    mov     r4, r0
    mov     r5, r1
    mov     r6, r2

    mov     r0, r4
    bl      StrLen
    mov     r7, r0

    mov     r0, r5
    bl      StrLen
    mov     r8, r0

    cmp     r7, r8
    ite     ge
    movge   r11, r7
    movlt   r11, r8

    // rnumber[0] olasi son elde icin ayrilir, rnumber[max+1] = '\0'
    add     r3, r11, #1
    movs    r0, #0
    strb    r0, [r6, r3]

    mov     r9, r11
    movs    r10, #0

AddLoop:
    cmp     r9, #0
    beq     AddDone

    movs    r0, #0
    cmp     r7, #0
    beq     NoFirst
    subs    r7, r7, #1
    ldrb    r0, [r4, r7]
    sub     r0, r0, #0x30
NoFirst:

    movs    r1, #0
    cmp     r8, #0
    beq     NoSecond
    subs    r8, r8, #1
    ldrb    r1, [r5, r8]
    sub     r1, r1, #0x30
NoSecond:

    add     r0, r0, r1
    add     r0, r0, r10

    movs    r10, #0
    cmp     r0, #10
    blt     NoCarry
    sub     r0, r0, #10
    movs    r10, #1
NoCarry:

    add     r0, r0, #0x30
    strb    r0, [r6, r9]
    subs    r9, r9, #1
    b       AddLoop

AddDone:
    add     r0, r10, #0x30
    strb    r0, [r6]
    cmp     r10, #0
    bne     Exit

    // Son elde 0 ise bastaki '0' karakterini sil
    movs    r9, #0
ShiftLoop:
    add     r3, r9, #1
    ldrb    r0, [r6, r3]
    strb    r0, [r6, r9]
    add     r9, r9, #1
    cmp     r0, #0
    bne     ShiftLoop

Exit:
    pop     {r4-r11, pc}

    .size   AssemblyCode, .-AssemblyCode


    .type   StrLen, %function
StrLen:
    mov     r3, r0
StrLenLoop:
    ldrb    r12, [r3], #1
    cmp     r12, #0
    bne     StrLenLoop
    sub     r0, r3, r0
    sub     r0, r0, #1
    bx      lr
    .size   StrLen, .-StrLen

    .end
