	.text
	.file	"comparisons.c"
	.section	syscall,"ax",@progbits
	.globl	comparisons
	.p2align	3
	.type	comparisons,@function
comparisons:
	r1 = a ll
	r0 = *(u64 *)(r1 + 0)
	r1 = b ll
	r8 = *(u64 *)(r1 + 0)
	r1 = 1
	*(u64 *)(r10 - 56) = r1
	r6 = 1
	if r8 s> r0 goto LBB0_2
	r6 = 0
LBB0_2:
	*(u64 *)(r10 - 24) = r1
	if r0 != r8 goto LBB0_4
	r1 = 0
	*(u64 *)(r10 - 24) = r1
LBB0_4:
	r2 = 1
	if r0 != 3 goto LBB0_6
	r2 = 0
LBB0_6:
	r1 = 1
	if r0 == 3 goto LBB0_8
	r1 = 0
LBB0_8:
	*(u64 *)(r10 - 104) = r1
	r1 = 3
	r7 = 1
	if r1 s> r0 goto LBB0_10
	r7 = 0
LBB0_10:
	r1 = 1
	*(u64 *)(r10 - 40) = r1
	if r0 s> r8 goto LBB0_12
	r1 = 0
	*(u64 *)(r10 - 40) = r1
LBB0_12:
	r1 = 1
	*(u64 *)(r10 - 16) = r1
	if r8 s>= r0 goto LBB0_14
	r1 = 0
	*(u64 *)(r10 - 16) = r1
LBB0_14:
	r1 = 1
	*(u64 *)(r10 - 32) = r1
	if r0 s>= r8 goto LBB0_16
	r1 = 0
	*(u64 *)(r10 - 32) = r1
LBB0_16:
	r1 = 1
	*(u64 *)(r10 - 72) = r1
	if r0 s> 3 goto LBB0_18
	r1 = 0
	*(u64 *)(r10 - 72) = r1
LBB0_18:
	r3 = 4
	r1 = 1
	*(u64 *)(r10 - 64) = r1
	if r3 s> r0 goto LBB0_20
	r1 = 0
	*(u64 *)(r10 - 64) = r1
LBB0_20:
	r1 = 1
	if r0 s> 2 goto LBB0_22
	r1 = 0
LBB0_22:
	*(u64 *)(r10 - 8) = r1
	r1 = 1
	*(u64 *)(r10 - 48) = r1
	if r8 > r0 goto LBB0_24
	r1 = 0
	*(u64 *)(r10 - 48) = r1
LBB0_24:
	r1 = -6
	r3 = 1
	if r1 s> r0 goto LBB0_26
	r3 = 0
LBB0_26:
	*(u64 *)(r10 - 208) = r3
	r3 = 1
	if r1 > r0 goto LBB0_28
	r3 = 0
LBB0_28:
	*(u64 *)(r10 - 192) = r3
	r1 = c ll
	r3 = -7
	r4 = 1
	if r3 s> r0 goto LBB0_30
	r4 = 0
LBB0_30:
	*(u64 *)(r10 - 216) = r4
	r1 = *(u64 *)(r1 + 0)
	r4 = 1
	if r3 > r0 goto LBB0_32
	r4 = 0
LBB0_32:
	r3 = 1
	if r0 != r1 goto LBB0_34
	r3 = 0
LBB0_34:
	*(u64 *)(r10 - 152) = r3
	r3 = 1
	if r0 == r1 goto LBB0_36
	r3 = 0
LBB0_36:
	*(u64 *)(r10 - 200) = r4
	*(u64 *)(r10 - 176) = r3
	r3 = 1
	if r0 s>= r1 goto LBB0_38
	r3 = 0
LBB0_38:
	r4 = 1
	if r1 s>= r0 goto LBB0_40
	r4 = 0
LBB0_40:
	r5 = 1
	if r0 s> r1 goto LBB0_42
	r5 = 0
LBB0_42:
	*(u64 *)(r10 - 120) = r3
	r3 = 1
	if r1 s> r0 goto LBB0_44
	r3 = 0
LBB0_44:
	*(u64 *)(r10 - 184) = r3
	*(u64 *)(r10 - 136) = r4
	r3 = 1
	if r0 >= r1 goto LBB0_46
	r3 = 0
LBB0_46:
	*(u64 *)(r10 - 160) = r5
	r4 = 1
	if r1 >= r0 goto LBB0_48
	r4 = 0
LBB0_48:
	r5 = 1
	if r0 > r1 goto LBB0_50
	r5 = 0
LBB0_50:
	r9 = 1
	if r1 > r0 goto LBB0_52
	r9 = 0
LBB0_52:
	r1 = 1
	*(u64 *)(r10 - 88) = r1
	r1 = 4
	if r1 > r0 goto LBB0_54
	r1 = 0
	*(u64 *)(r10 - 88) = r1
LBB0_54:
	r1 = 1
	*(u64 *)(r10 - 96) = r1
	r1 = 3
	if r1 > r0 goto LBB0_56
	r1 = 0
	*(u64 *)(r10 - 96) = r1
LBB0_56:
	r1 = 1
	if r0 > 3 goto LBB0_58
	r1 = 0
LBB0_58:
	*(u64 *)(r10 - 304) = r1
	r1 = 1
	if r0 >= r8 goto LBB0_60
	r1 = 0
LBB0_60:
	*(u64 *)(r10 - 144) = r5
	r5 = 1
	*(u64 *)(r10 - 80) = r5
	if r0 > r8 goto LBB0_62
	r5 = 0
	*(u64 *)(r10 - 80) = r5
LBB0_62:
	r5 = 1
	if r0 > 2 goto LBB0_64
	r5 = 0
LBB0_64:
	*(u64 *)(r10 - 320) = r5
	*(u64 *)(r10 - 168) = r9
	r5 = 1
	if r8 >= r0 goto LBB0_66
	r5 = 0
LBB0_66:
	*(u64 *)(r10 - 232) = r5
	*(u64 *)(r10 - 128) = r4
	r9 = 1
	if r0 == r8 goto LBB0_68
	r9 = 0
LBB0_68:
	r4 = 1
	r5 = r7
	if r0 == -7 goto LBB0_70
	r4 = 0
LBB0_70:
	*(u64 *)(r10 - 112) = r3
	r3 = 1
	if r0 s> -7 goto LBB0_72
	r3 = 0
LBB0_72:
	*(u64 *)(r10 - 312) = r3
	r3 = 1
	if r0 != -7 goto LBB0_74
	r3 = 0
LBB0_74:
	*(u64 *)(r10 - 328) = r3
	r3 = 1
	if r0 > -7 goto LBB0_76
	r3 = 0
LBB0_76:
	r7 = 1
	if r0 s> -8 goto LBB0_78
	r7 = 0
LBB0_78:
	*(u64 *)(r10 - 288) = r7
	r7 = 1
	if r0 > -8 goto LBB0_80
	r7 = 0
LBB0_80:
	*(u64 *)(r10 - 280) = r3
	*(u64 *)(r10 - 272) = r7
	r7 = 1
	r0 = 3
	if r0 s> r8 goto LBB0_82
	r7 = 0
LBB0_82:
	r3 = r6
	*(u64 *)(r10 - 264) = r7
	r0 = 1
	r7 = 3
	if r7 > r8 goto LBB0_84
	r0 = 0
LBB0_84:
	r7 = 1
	r6 = 4
	if r6 s> r8 goto LBB0_86
	r7 = 0
LBB0_86:
	*(u64 *)(r10 - 256) = r7
	*(u64 *)(r10 - 224) = r1
	r1 = 1
	if r6 > r8 goto LBB0_88
	r1 = 0
LBB0_88:
	*(u64 *)(r10 - 248) = r0
	*(u64 *)(r10 - 240) = r1
	r2 <<= 1
	r6 = r3
	r1 = r6
	r1 <<= 2
	r7 = *(u64 *)(r10 - 24)
	r7 <<= 1
	r3 = 1
	if r8 != 3 goto LBB0_90
	r3 = 0
LBB0_90:
	*(u64 *)(r10 - 296) = r3
	r0 = *(u64 *)(r10 - 104)
	r2 |= r0
	r5 <<= 2
	r7 |= r1
	r1 = *(u64 *)(r10 - 40)
	r1 <<= 3
	r0 = 1
	if r8 == 3 goto LBB0_92
	r0 = 0
LBB0_92:
	*(u64 *)(r10 - 104) = r6
	r2 |= r5
	r7 |= r1
	r1 = *(u64 *)(r10 - 16)
	r1 <<= 4
	r5 = *(u64 *)(r10 - 72)
	r5 <<= 3
	r3 = 1
	if r8 s> 2 goto LBB0_94
	r3 = 0
LBB0_94:
	r2 |= r5
	r7 |= r1
	r6 = *(u64 *)(r10 - 32)
	r6 <<= 5
	r5 = *(u64 *)(r10 - 64)
	r5 <<= 4
	r1 = 1
	if r8 s> 3 goto LBB0_96
	r1 = 0
LBB0_96:
	*(u64 *)(r10 - 336) = r1
	r2 |= r5
	r7 |= r6
	r5 = *(u64 *)(r10 - 8)
	r5 <<= 5
	*(u64 *)(r10 - 8) = r5
	r6 = *(u64 *)(r10 - 48)
	r6 <<= 6
	r1 = 1
	if r8 > 2 goto LBB0_98
	r1 = 0
LBB0_98:
	*(u64 *)(r10 - 72) = r3
	*(u64 *)(r10 - 64) = r1
	r5 = *(u64 *)(r10 - 8)
	r2 |= r5
	r7 |= r6
	if r8 > 3 goto LBB0_100
	r6 = 0
	*(u64 *)(r10 - 56) = r6
LBB0_100:
	r1 = *(u64 *)(r10 - 96)
	r1 <<= 6
	r2 |= r1
	r6 = flag ll
	r8 = *(u64 *)(r10 - 40)
	*(u64 *)(r6 + 0) = r8
	r1 = *(u64 *)(r10 - 304)
	r1 <<= 7
	r2 += r1
	r1 = *(u64 *)(r10 - 88)
	r1 <<= 8
	r2 += r1
	r1 = *(u64 *)(r10 - 320)
	r1 <<= 9
	r2 += r1
	r4 <<= 10
	r2 += r4
	r7 |= r9
	r1 = *(u64 *)(r10 - 80)
	r4 = r1
	r4 <<= 7
	r7 += r4
	r6 = *(u64 *)(r10 - 232)
	r4 = r6
	r4 <<= 8
	r7 += r4
	r5 = *(u64 *)(r10 - 224)
	r4 = r5
	r4 <<= 9
	r7 += r4
	r9 <<= 10
	r7 += r9
	r3 = *(u64 *)(r10 - 328)
	r3 <<= 11
	r2 += r3
	r3 = *(u64 *)(r10 - 216)
	r3 <<= 12
	r2 += r3
	r3 = *(u64 *)(r10 - 312)
	r3 <<= 13
	r2 += r3
	r3 = *(u64 *)(r10 - 208)
	r3 <<= 14
	r2 += r3
	r3 = *(u64 *)(r10 - 24)
	r3 <<= 11
	r7 += r3
	r3 = results ll
	*(u64 *)(r3 + 16) = r8
	r8 <<= 12
	r7 += r8
	r4 = *(u64 *)(r10 - 104)
	r4 <<= 13
	r7 += r4
	r4 = *(u64 *)(r10 - 288)
	r4 <<= 15
	r2 += r4
	r4 = *(u64 *)(r10 - 200)
	r4 <<= 16
	r2 += r4
	r4 = *(u64 *)(r10 - 280)
	r4 <<= 17
	r2 += r4
	r4 = *(u64 *)(r10 - 192)
	r4 <<= 18
	r2 += r4
	r4 = *(u64 *)(r10 - 32)
	r4 <<= 14
	r7 += r4
	r4 = *(u64 *)(r10 - 16)
	r4 <<= 15
	r7 += r4
	r1 <<= 16
	r7 += r1
	r4 = *(u64 *)(r10 - 48)
	r4 <<= 17
	r7 += r4
	r1 = *(u64 *)(r10 - 272)
	r1 <<= 19
	r2 += r1
	r0 <<= 20
	r2 += r0
	r1 = *(u64 *)(r10 - 296)
	r1 <<= 21
	r2 += r1
	r1 = *(u64 *)(r10 - 264)
	r1 <<= 22
	r2 += r1
	r5 <<= 18
	r7 += r5
	r6 <<= 19
	r7 += r6
	r4 = *(u64 *)(r10 - 176)
	r4 <<= 20
	r7 += r4
	r4 = *(u64 *)(r10 - 152)
	r4 <<= 21
	r7 += r4
	r1 = *(u64 *)(r10 - 336)
	r1 <<= 23
	r2 += r1
	r1 = *(u64 *)(r10 - 256)
	r1 <<= 24
	r2 += r1
	r1 = *(u64 *)(r10 - 72)
	r1 <<= 25
	r2 += r1
	r1 = *(u64 *)(r10 - 248)
	r1 <<= 26
	r2 += r1
	r1 = *(u64 *)(r10 - 184)
	r1 <<= 22
	r7 += r1
	r1 = *(u64 *)(r10 - 160)
	r1 <<= 23
	r7 += r1
	r1 = *(u64 *)(r10 - 136)
	r1 <<= 24
	r7 += r1
	r1 = *(u64 *)(r10 - 120)
	r1 <<= 25
	r7 += r1
	r1 = *(u64 *)(r10 - 56)
	r1 <<= 27
	r2 += r1
	r1 = *(u64 *)(r10 - 240)
	r1 <<= 28
	r2 += r1
	r1 = *(u64 *)(r10 - 64)
	r1 <<= 29
	r2 += r1
	*(u64 *)(r3 + 8) = r2
	r1 = *(u64 *)(r10 - 168)
	r1 <<= 26
	r7 += r1
	r1 = *(u64 *)(r10 - 144)
	r1 <<= 27
	r7 += r1
	r1 = *(u64 *)(r10 - 128)
	r1 <<= 28
	r7 += r1
	r1 = *(u64 *)(r10 - 112)
	r1 <<= 29
	r7 += r1
	*(u64 *)(r3 + 0) = r7
	r0 = 0
	exit
.Lfunc_end0:
	.size	comparisons, .Lfunc_end0-comparisons

	.type	a,@object
	.data
	.globl	a
	.p2align	3, 0x0
a:
	.quad	3
	.size	a, 8

	.type	b,@object
	.globl	b
	.p2align	3, 0x0
b:
	.quad	-7
	.size	b, 8

	.type	c,@object
	.globl	c
	.p2align	3, 0x0
c:
	.quad	3
	.size	c, 8

	.type	flag,@object
	.section	.bss,"aw",@nobits
	.globl	flag
	.p2align	3, 0x0
flag:
	.quad	0
	.size	flag, 8

	.type	results,@object
	.globl	results
	.p2align	3, 0x0
results:
	.zero	24
	.size	results, 24

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym comparisons
	.addrsig_sym LICENSE
