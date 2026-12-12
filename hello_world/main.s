.intel_syntax noprefix
.global _start

.section .data
string: .ascii "hello wolrd\n"
string_len =  . - string

.section  .text
_start:
  mov rax,1
  mov rdi,1
  lea rsi,[string]
  mov rdx,string_len
  syscall
  mov rax,60
  xor rdi,rdi
  syscall
