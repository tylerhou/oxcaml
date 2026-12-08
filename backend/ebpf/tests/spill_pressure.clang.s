	.text
	.file	"spill_pressure.c"
	.section	syscall,"ax",@progbits
	.globl	spill_pressure
	.p2align	3
	.type	spill_pressure,@function
spill_pressure:
	r2 = b ll
	r3 = *(u64 *)(r2 + 0)
	r3 += 2
	r4 = a ll
	r1 = *(u64 *)(r4 + 0)
	*(u64 *)(r4 + 0) = r3
	r3 = c ll
	r4 = *(u64 *)(r3 + 0)
	r4 += 3
	*(u64 *)(r2 + 0) = r4
	r2 = d ll
	r4 = *(u64 *)(r2 + 0)
	r4 += 4
	*(u64 *)(r3 + 0) = r4
	r3 = e ll
	r4 = *(u64 *)(r3 + 0)
	r4 += 5
	*(u64 *)(r2 + 0) = r4
	r2 = f ll
	r4 = *(u64 *)(r2 + 0)
	r4 += 6
	*(u64 *)(r3 + 0) = r4
	r3 = g ll
	r4 = *(u64 *)(r3 + 0)
	r4 += 7
	*(u64 *)(r2 + 0) = r4
	r2 = h ll
	r4 = *(u64 *)(r2 + 0)
	r4 += 8
	*(u64 *)(r3 + 0) = r4
	r3 = i ll
	r4 = *(u64 *)(r3 + 0)
	r4 += 9
	r5 = l ll
	r0 = *(u64 *)(r5 + 0)
	r6 = k ll
	r7 = *(u64 *)(r6 + 0)
	r8 = j ll
	r9 = *(u64 *)(r8 + 0)
	*(u64 *)(r2 + 0) = r4
	r9 += 10
	*(u64 *)(r3 + 0) = r9
	r7 += 11
	*(u64 *)(r8 + 0) = r7
	r0 += 12
	*(u64 *)(r6 + 0) = r0
	r1 += 1
	*(u64 *)(r5 + 0) = r1
	r0 = 0
	exit
.Lfunc_end0:
	.size	spill_pressure, .Lfunc_end0-spill_pressure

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

	.type	g,@object
	.globl	g
	.p2align	3, 0x0
g:
	.quad	6
	.size	g, 8

	.type	h,@object
	.globl	h
	.p2align	3, 0x0
h:
	.quad	7
	.size	h, 8

	.type	i,@object
	.globl	i
	.p2align	3, 0x0
i:
	.quad	8
	.size	i, 8

	.type	j,@object
	.globl	j
	.p2align	3, 0x0
j:
	.quad	9
	.size	j, 8

	.type	k,@object
	.globl	k
	.p2align	3, 0x0
k:
	.quad	10
	.size	k, 8

	.type	l,@object
	.globl	l
	.p2align	3, 0x0
l:
	.quad	11
	.size	l, 8

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym spill_pressure
	.addrsig_sym LICENSE
