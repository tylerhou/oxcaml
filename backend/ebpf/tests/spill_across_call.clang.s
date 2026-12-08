	.text
	.file	"spill_across_call.c"
	.section	syscall,"ax",@progbits
	.globl	spill_across_call
	.p2align	3
	.type	spill_across_call,@function
spill_across_call:
	r2 = e ll
	r1 = f ll
	r3 = a ll
	r3 = *(u64 *)(r3 + 0)
	*(u64 *)(r10 - 8) = r3
	r1 = *(u64 *)(r1 + 0)
	*(u64 *)(r10 - 16) = r1
	r6 = *(u64 *)(r2 + 0)
	r1 = d ll
	r7 = *(u64 *)(r1 + 0)
	r1 = c ll
	r8 = *(u64 *)(r1 + 0)
	r1 = b ll
	r9 = *(u64 *)(r1 + 0)
	r9 += 2
	call 5
	r1 = a ll
	*(u64 *)(r1 + 0) = r9
	r8 += 3
	r1 = b ll
	*(u64 *)(r1 + 0) = r8
	r7 += 4
	r1 = c ll
	*(u64 *)(r1 + 0) = r7
	r6 += 5
	r1 = d ll
	*(u64 *)(r1 + 0) = r6
	r1 = *(u64 *)(r10 - 16)
	r1 += 6
	r2 = e ll
	*(u64 *)(r2 + 0) = r1
	r1 = *(u64 *)(r10 - 8)
	r1 += 1
	r2 = f ll
	*(u64 *)(r2 + 0) = r1
	r0 = 0
	exit
.Lfunc_end0:
	.size	spill_across_call, .Lfunc_end0-spill_across_call

	.type	a,@object
	.section	.bss,"aw",@nobits
	.globl	a
	.p2align	3, 0x0
a:
	.quad	0
	.size	a, 8

	.type	b,@object
	.data
	.globl	b
	.p2align	3, 0x0
b:
	.quad	1
	.size	b, 8

	.type	c,@object
	.globl	c
	.p2align	3, 0x0
c:
	.quad	2
	.size	c, 8

	.type	d,@object
	.globl	d
	.p2align	3, 0x0
d:
	.quad	3
	.size	d, 8

	.type	e,@object
	.globl	e
	.p2align	3, 0x0
e:
	.quad	4
	.size	e, 8

	.type	f,@object
	.globl	f
	.p2align	3, 0x0
f:
	.quad	5
	.size	f, 8

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym spill_across_call
	.addrsig_sym LICENSE
