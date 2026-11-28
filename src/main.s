.globl _start

.section .text
_start:
	movq $0x3c, %rax
	movq $0x0, %rdi
	syscall
