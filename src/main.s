/* Copyright (c) 2026 MasterDragon863 (Saad Varshani) */
.globl _start
.globl INST_SIZE
.globl exit_failure

.equ O_RDONLY, 0
.equ O_CREAT, 64
.equ O_WRONLY, 1
.equ S_IRWXU, 448
.equ INST_SIZE, 5
.equ MEM_TAPE_SIZE, 256

.section .bss
.comm inst, INST_SIZE
.comm fd, 4
.comm inst_id, 4
.comm mem, MEM_TAPE_SIZE

.section .data
.Lmem_file:
	.asciz "./mem"

.section .text
_start:
	cmpq $0x2, (%rsp)
	jne exit_failure

.Lopen_file:
	movq 16(%rsp), %rdi
	movq $O_RDONLY, %rsi
	movq $0x0, %rdx
	movq $0x2, %rax
	syscall

	movq %rax, fd(%rip)
.Lread_file:
	movq fd(%rip), %rdi
	leaq inst(%rip), %rsi
	movq $INST_SIZE, %rdx
	movq $0x0, %rax
	syscall

	cmpq $0x5, %rax
	jne .Lprint_mem
	incl inst_id(%rip)
	call parse
	jmp .Lread_file

.Lprint_mem:
	movq $.Lmem_file, %rdi
	movq $(O_CREAT | O_WRONLY), %rsi
	movq $S_IRWXU, %rdx
	movq $0x2, %rax
	syscall

	movq %rax, %rbx
	xorq %r13, %r13
	leaq mem(%rip), %r12

.Lwrite_to_memfile:
	cmpq $0xFF, %r13
	je .Lexit_success

	movq %rbx, %rdi
	leaq (%r12, %r13, 1), %rsi
	movq $0x1, %rdx
	movq $0x1, %rax
	syscall

	incq %r13
	jmp .Lwrite_to_memfile

.Lexit_success:
	movq $0x0, %rdi
	movq $0x3c, %rax
	syscall

exit_failure:
	movq $0x1, %rdi
	movq $0x3c, %rax
	syscall
