bits 64
default rel
global main

section .data
    byte_value    db 0x2A
    word_value    dw 0x1234
    dword_value   dd 0x12345678
    qword_value   dq 0x1122334455667788
    first_number  dq 125
    second_number dq 8
    signed_number dq -37

    MULTIPLIER equ 3

section .bss
    saved_byte    resq 1
    saved_word    resq 1
    saved_dword   resq 1
    saved_qword   resq 1
    saved_first   resq 1
    saved_second  resq 1
    sum_result    resq 1
    diff_result   resq 1
    product       resq 1
    quotient      resq 1
    remainder     resq 1
    signed_result resq 1

section .text
main:
    ; Copy values from .data to .bss through registers.
    movzx rax, byte [byte_value]
    mov [saved_byte], rax

    movzx rax, word [word_value]
    mov [saved_word], rax

    mov eax, [dword_value]  ; Writing EAX clears the upper half of RAX.
    mov [saved_dword], rax

    mov rax, [qword_value]
    mov [saved_qword], rax

    mov rax, [first_number]
    mov [saved_first], rax
    mov rcx, [second_number]
    mov [saved_second], rcx

    ; RCX keeps the second operand throughout the calculations.
    add rax, rcx
    mov [sum_result], rax

    mov rax, [first_number]
    sub rax, rcx
    mov [diff_result], rax

    mov rax, [first_number]
    imul rax, rcx
    mov [product], rax

    mov rax, [first_number]
    xor edx, edx            ; DIV uses RDX:RAX, so start with RDX = 0.
    div rcx                 ; RAX = quotient, RDX = remainder
    mov [quotient], rax
    mov [remainder], rdx

    mov rax, [signed_number]
    add rax, rcx
    mov [signed_result], rax

inspect_results:            ; Break here before clearing RAX.
    xor eax, eax
    ret
