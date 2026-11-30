/* Copyright (c) 2026 MasterDragon863 (Saad Varshani) */
.globl parse

.section .data
.Ljmb_fail:
	.ascii "Failed to Jump back as requested jump amount is too far back\n"
.Ljmb_fail_len:
	.int 61
	
.section .bss
.lcomm read_byte, 1

.section .text
parse:
	pushq %rbx
	pushq %r12
	pushq %r13

	movb inst(%rip), %bl

	leaq inst(%rip), %rax
	movw 1(%rax), %di
	call parse_num
	movq %rax, %r12

	leaq inst(%rip), %rax
	movw 3(%rax), %di
	call parse_num
	movq %rax, %r13

	leaq mem(%rip), %rax

	cmp $'*', %bl
	je .Lparse_set
	cmp $'|', %bl
	je .Lparse_mov
	cmp $'\', %bl
	je .Lparse_mvr
	cmp $'/', %bl
	je .Lparse_vrm
	cmp $'+', %bl
	je .Lparse_add
	cmp $'-', %bl
	je .Lparse_sub
	cmp $']', %bl
	je .Lparse_jmf
	cmp $'[', %bl
	je .Lparse_jmb
	cmp $'=', %bl
	je .Lparse_equ
	cmp $'<', %bl
	je .Lparse_out
	cmp $'>', %bl
	je .Lparse_cin

	jmp exit_failure

.Lparse_set:
	movq %r12, (%rax, %r13)
	jmp .Lreturn
.Lparse_mov:
	movb (%rax, %r12), %r12b
	movb %r12b, (%rax, %r13)
	jmp .Lreturn
.Lparse_mvr:
	movzbq (%rax, %r13), %rbx
	movb (%rax, %r12), %r12b
	movb %r12b, (%rax, %rbx)
	jmp .Lreturn
.Lparse_vrm:
	movzbq (%rax, %r12), %rbx
	movb (%rax, %rbx), %r12b
	movb %r12b, (%rax, %r13)
	jmp .Lreturn
.Lparse_add:
	movb (%rax, %r12), %r12b
	addb (%rax, %r13), %r12b
	movb %r12b, (%rax, %r13)
	jmp .Lreturn
.Lparse_sub:
	movb (%rax, %r13), %bl
	subb (%rax, %r12), %bl
	movb %bl, (%rax, %r13)
	jmp .Lreturn

.Lparse_jmf:
	movb (%rax, %r12), %r12b
	cmpb $0x0, %r12b
	je .Lreturn

	movl inst_id(%rip), %r12d
	addq %r13, %r12
	movl %r12d, inst_id(%rip)

	imulq $INST_SIZE, %r12 ,%rsi
	movq fd(%rip), %rdi
	movq $0x0, %rdx
	movq $0x8, %rax
	syscall
	jmp .Lreturn

.Lparse_jmb:
	movb (%rax, %r12), %r12b
	cmpb $0x0, %r12b
	je .Lreturn
	cmpl inst_id(%rip), %r13d
	jg .Ljmb_failure

	movl inst_id(%rip), %r12d
	subq %r13, %r12
	movl %r12d, inst_id(%rip)

	imulq $INST_SIZE, %r12 ,%rsi
	movl fd(%rip), %edi
	movq $0x0, %rdx
	movq $0x8, %rax
	syscall

	jmp .Lreturn
.Ljmb_failure:
	movq $0x1, %rax
	movq $0x1, %rdi
	leaq .Ljmb_fail, %rsi
	movq .Ljmb_fail_len, %rdx
	syscall
	jmp exit_failure

.Lparse_equ:
	movq $0x1, %r8
	xorq %rcx, %rcx
	movb (%rax, %r12), %r12b
	movb (%rax, %r13), %bl
	cmpb %r12b, %bl
	cmoveq %r8, %rcx
	movq %rcx, (%rax, %r13)
	jmp .Lreturn

.Lparse_out:
	movb (%rax, %r12), %bl
	pushw %bx
	movq $0x1, %rdi
	movq %rsp, %rsi
	movq $0x1, %rdx
	movq $0x1, %rax
	syscall
	popw %bx
	jmp .Lreturn
.Lparse_cin:
	movq %rax, %rbx
.Lcin_read:
	movq $0x0, %rdi
	leaq read_byte(%rip), %rsi
	movq $0x1, %rdx
	xorq %rax, %rax
	syscall

	cmpq $0, %rax
	jle .Lreturn

	movzbq read_byte(%rip), %rax
	cmpb $'\n', %al
	je .Lcin_read
	movb %al, (%rbx, %r13)
	jmp .Lreturn
.Lreturn:
	popq %r13
	popq %r12
	popq %rbx
	ret

get_digit:
	cmpq $0x41, %rdi

	movq $0x30, %rcx
	movq $0x37, %r8
	cmovgeq %r8, %rcx
	movq %rdi, %rax
	subq %rcx, %rax

	ret

parse_num:
	pushq %rbx
	xorq %rbx, %rbx
	movw %di, %bx

	movzbq %bl, %rdi
	call get_digit
	movb %bh, %bl
	movzbq %bl, %rdi
	movq %rax, %rbx
	call get_digit

	shlq $0x4, %rbx
	addq %rbx, %rax

	pop %rbx
	ret
