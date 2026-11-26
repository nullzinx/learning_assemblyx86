
.intel_syntax noprefix
.global _start

.section .bss
buf: .skip 32

.section .text
_start:
    # Salva e valida o operador
    mov rax, [rsp]

    cmp rax, 4
    je binary

    cmp rax, 3
    je unary

    jmp invalid

binary:
    mov r14, [rsp + 24]

    cmp BYTE PTR [r14], '+'
    je addition
    cmp BYTE PTR [r14],'*'
    je multiplication
    cmp BYTE PTR [r14],'&'
    je and_logic
    cmp BYTE PTR [r14],'|'
    je or_logic
    cmp BYTE PTR [r14],'^'
    je xor_logic
    cmp BYTE PTR [r14], '-'
    jne invalid


    mov rdi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rdi, [rsp + 32]
    call atoi

    sub r12, rax
    mov rax, r12
    jmp print

unary:
    mov r14, [rsp + 16]

    cmp BYTE PTR [r14], '-'
    je unary_neg

    cmp BYTE PTR [r14], '~'
    je unary_not

    jmp invalid

unary_neg:
    mov rdi, [rsp + 24]
    call atoi
    neg rax
    jmp print

unary_not:
    mov rdi, [rsp + 24]
    call atoi
    not rax
    jmp print

addition:
    # Soma
    mov rdi, [rsp + 16]
    call atoi
    mov r12, rax

    mov rdi, [rsp + 32]
    call atoi

    add rax, r12
    jmp print

multiplication:
  mov rdi,[rsp + 16]
  call atoi
  mov r12,rax
  mov rdi,[rsp + 32]
  call atoi
  imul rax,r12
  jmp print

and_logic:
  mov rdi, [rsp + 16]
  call atoi
  mov r12, rax
  mov rdi, [rsp + 32]
  call atoi
  and rax, r12
  jmp print

or_logic:
  mov rdi, [rsp + 16]
  call atoi
  mov r12, rax
  mov rdi, [rsp + 32]
  call atoi
  or rax, r12
  jmp print

xor_logic:
    mov rdi, [rsp + 16]
    call atoi
    mov r12, rax
    mov rdi, [rsp + 32]
    call atoi
    xor rax, r12
    jmp print

invalid:
    mov rax, 60
    mov rdi, 1
    syscall

print:
    xor r13, r13

    test rax, rax
    jns convert

    neg rax
    mov r13, 1

convert:
    lea rsi, [buf + 31]
    mov BYTE PTR [rsi], 10
    mov rcx, 1
    mov rbx, 10

convert_loop:
    xor rdx, rdx
    div rbx

    add dl, '0'
    dec rsi
    mov [rsi], dl
    inc rcx

    test rax, rax
    jnz convert_loop

    test r13, r13
    jz write

    dec rsi
    mov BYTE PTR [rsi], '-'
    inc rcx

write:
    mov rax, 1
    mov rdi, 1
    mov rdx, rcx
    syscall

    mov rax, 60
    xor rdi, rdi
    syscall

atoi:
    xor rax, rax

atoi_loop:
    movzx rbx, BYTE PTR [rdi]
    test bl, bl
    jz atoi_done

    imul rax, 10
    sub rbx, '0'
    add rax, rbx

    inc rdi
    jmp atoi_loop

atoi_done:
    ret

