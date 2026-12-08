	.text
	.file	"live_across_call.c"
	.section	syscall,"ax",@progbits
	.globl	live_across_call
	.p2align	3
	.type	live_across_call,@function
live_across_call:
	r6 = b ll
	r7 = *(u64 *)(r6 + 0)
	r8 = a ll
	r9 = *(u64 *)(r8 + 0)
	r9 += 1
	call 5
	*(u64 *)(r8 + 0) = r9
	r7 += 2
	*(u64 *)(r6 + 0) = r7
	r0 = 0
	exit
.Lfunc_end0:
	.size	live_across_call, .Lfunc_end0-live_across_call

	.type	a,@object
	.section	.bss,"aw",@nobits
	.globl	a
	.p2align	3, 0x0
a:
	.quad	0
	.size	a, 8

	.type	b,@object
	.globl	b
	.p2align	3, 0x0
b:
	.quad	0
	.size	b, 8

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym live_across_call
	.addrsig_sym LICENSE
