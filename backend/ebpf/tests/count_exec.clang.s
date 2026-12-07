	.text
	.file	"count_exec.c"
	.section	"tracepoint/syscalls/sys_enter_execve","ax",@progbits
	.globl	count_exec
	.p2align	3
	.type	count_exec,@function
count_exec:
	r1 = exec_count ll
	r2 = *(u64 *)(r1 + 0)
	r2 += 1
	*(u64 *)(r1 + 0) = r2
	r2 *= 3
	r1 = weighted ll
	r3 = *(u64 *)(r1 + 0)
	r2 += r3
	r2 += 1
	*(u64 *)(r1 + 0) = r2
	r0 = 0
	exit
.Lfunc_end0:
	.size	count_exec, .Lfunc_end0-count_exec

	.type	exec_count,@object
	.section	.bss,"aw",@nobits
	.globl	exec_count
	.p2align	3, 0x0
exec_count:
	.quad	0
	.size	exec_count, 8

	.type	weighted,@object
	.globl	weighted
	.p2align	3, 0x0
weighted:
	.quad	0
	.size	weighted, 8

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym count_exec
	.addrsig_sym LICENSE
