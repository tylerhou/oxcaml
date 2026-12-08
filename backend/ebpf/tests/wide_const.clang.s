	.text
	.file	"wide_const.c"
	.section	syscall,"ax",@progbits
	.globl	wide_const
	.p2align	3
	.type	wide_const,@function
wide_const:
	r1 = narrow ll
	r2 = -2147483648
	*(u64 *)(r1 + 0) = r2
	r1 = wide ll
	r2 = 2147483648 ll
	*(u64 *)(r1 + 0) = r2
	r0 = 0
	exit
.Lfunc_end0:
	.size	wide_const, .Lfunc_end0-wide_const

	.type	wide,@object
	.section	.bss,"aw",@nobits
	.globl	wide
	.p2align	3, 0x0
wide:
	.quad	0
	.size	wide, 8

	.type	narrow,@object
	.globl	narrow
	.p2align	3, 0x0
narrow:
	.quad	0
	.size	narrow, 8

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym wide_const
	.addrsig_sym LICENSE
