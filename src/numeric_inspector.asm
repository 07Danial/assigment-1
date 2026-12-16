; numeric_inspector.asm
; NASM x86-64, Intel syntax. The program intentionally produces no console output;
; inspect the named memory locations in SASM after execution.

default rel
global main

section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37

    MULTIPLIER      equ 3

section .bss
    byte_loaded     resq 1
    word_loaded     resq 1
    dword_loaded    resq 1
    qword_loaded    resq 1
    first_loaded    resq 1
    second_loaded   resq 1

    sum_result      resq 1
    difference_result resq 1
    product_result  resq 1
    quotient_result resq 1
    remainder_result resq 1
    signed_result   resq 1
    verification_status resb 1 ; 1 only when all saved copies match

section .text
main:
    mov rbp, rsp; for correct debugging
    ; Load smaller values into 64-bit registers with zero extension.
    movzx rax, byte [byte_value]
    mov   [byte_loaded], rax

    movzx r10, word [word_value]
    mov   [word_loaded], r10

    ; Writing a 32-bit register zeroes the upper half of its 64-bit register.
    mov   ecx, [dword_value]
    mov   [dword_loaded], rcx

    mov   rdx, [qword_value]
    mov   [qword_loaded], rdx

    mov   r8,  [first_number]
    mov   [first_loaded], r8
    mov   r9,  [second_number]
    mov   [second_loaded], r9

    ; Compare each saved copy with its source. The flag is 1 if all match.
    mov byte [verification_status], 0
    movzx r10, byte [byte_value]
    cmp r10, [byte_loaded]
    jne .copies_checked
    movzx r10, word [word_value]
    cmp r10, [word_loaded]
    jne .copies_checked
    mov r10d, [dword_value]
    cmp r10, [dword_loaded]
    jne .copies_checked
    mov r10, [qword_value]
    cmp r10, [qword_loaded]
    jne .copies_checked
    mov r10, [first_number]
    cmp r10, [first_loaded]
    jne .copies_checked
    mov r10, [second_number]
    cmp r10, [second_loaded]
    jne .copies_checked
    mov byte [verification_status], 1
.copies_checked:

    ; Addition: 125 + 8 = 133.
    mov   rax, [first_number]
    add   rax, [second_number]
    mov   [sum_result], rax

    ; Subtraction: 125 - 8 = 117.
    mov   rax, [first_number]
    sub   rax, [second_number]
    mov   [difference_result], rax

    ; Multiplication: 125 * 8 = 1000.
    mov   rax, [first_number]
    imul  rax, qword [second_number]
    mov   [product_result], rax

    ; Unsigned division uses RDX:RAX as the dividend. Clear RDX first.
    mov   rax, [first_number]
    xor   rdx, rdx
    div   qword [second_number]
    mov   [quotient_result], rax
    mov   [remainder_result], rdx

    ; Signed two's-complement addition: -37 + 8 = -29.
    mov   rax, [signed_number]
    add   rax, [second_number]
    mov   [signed_result], rax

    ; Return success to the SASM runtime.
    xor   eax, eax
    ret



