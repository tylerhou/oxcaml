	.text
	.file	"branches.c"
	.section	syscall,"ax",@progbits
	.globl	branches
	.p2align	3
	.type	branches,@function
branches:
	r1 = a ll
	r3 = *(u64 *)(r1 + 0)
	r0 = 1
	r2 = 1
	if r3 == 3 goto LBB0_2
	r2 = 2
LBB0_2:
	r1 = r2
	r1 |= 4
	r5 = 3
	if r5 s> r3 goto LBB0_4
	r1 = r2
LBB0_4:
	r2 = r1
	r2 |= 8
	if r3 s> 3 goto LBB0_6
	r2 = r1
LBB0_6:
	r4 = 4
	r1 = r2
	r1 |= 16
	if r4 s> r3 goto LBB0_8
	r1 = r2
LBB0_8:
	r2 = r1
	r2 += 32
	if r3 s> 2 goto LBB0_10
	r2 = r1
LBB0_10:
	r1 = r2
	r1 += 64
	if r5 > r3 goto LBB0_12
	r1 = r2
LBB0_12:
	r2 = r1
	r2 += 128
	if r3 > 3 goto LBB0_14
	r2 = r1
LBB0_14:
	r1 = r2
	r1 += 256
	if r4 > r3 goto LBB0_16
	r1 = r2
LBB0_16:
	r2 = r1
	r2 += 512
	if r3 > 2 goto LBB0_18
	r2 = r1
LBB0_18:
	r8 = 1024
	r1 = 1024
	if r3 == -7 goto LBB0_20
	r1 = 2048
LBB0_20:
	r2 += r1
	r1 = -7
	r5 = r2
	r5 += 4096
	if r1 s> r3 goto LBB0_22
	r5 = r2
LBB0_22:
	r4 = r5
	r4 += 8192
	if r3 s> -7 goto LBB0_24
	r4 = r5
LBB0_24:
	r2 = -6
	r5 = r4
	r5 += 16384
	if r2 s> r3 goto LBB0_26
	r5 = r4
LBB0_26:
	r4 = r5
	r4 += 32768
	if r3 s> -8 goto LBB0_28
	r4 = r5
LBB0_28:
	r5 = r4
	r5 += 65536
	if r1 > r3 goto LBB0_30
	r5 = r4
LBB0_30:
	r1 = r5
	r1 += 131072
	if r3 > -7 goto LBB0_32
	r1 = r5
LBB0_32:
	r5 = r1
	r5 += 262144
	if r2 > r3 goto LBB0_34
	r5 = r1
LBB0_34:
	r1 = b ll
	r4 = *(u64 *)(r1 + 0)
	if r3 == r4 goto LBB0_36
	r0 = 2
LBB0_36:
	r7 = r0
	r7 |= 4
	if r4 s> r3 goto LBB0_38
	r7 = r0
LBB0_38:
	r1 = 8
	if r3 s> r4 goto LBB0_40
	r1 = 16
LBB0_40:
	r7 |= r1
	if r4 s> r3 goto LBB0_42
	r7 |= 32
LBB0_42:
	r0 = 128
	if r3 > r4 goto LBB0_44
	r0 = 256
LBB0_44:
	r1 = 131072
	if r4 > r3 goto LBB0_46
	r1 = 262144
LBB0_46:
	r2 = 8192
	if r4 s> r3 goto LBB0_48
	r2 = 16384
LBB0_48:
	*(u64 *)(r10 - 16) = r1
	*(u64 *)(r10 - 8) = r5
	if r3 == r4 goto LBB0_50
	r8 = 2048
LBB0_50:
	r1 = c ll
	r1 = *(u64 *)(r1 + 0)
	r5 = 134217728
	if r3 > r1 goto LBB0_52
	r5 = 268435456
LBB0_52:
	r9 = 8388608
	if r3 s> r1 goto LBB0_54
	r9 = 16777216
LBB0_54:
	r6 = r7
	r6 |= 64
	if r4 > r3 goto LBB0_56
	r6 = r7
LBB0_56:
	r6 += r0
	if r4 > r3 goto LBB0_58
	r6 += 512
LBB0_58:
	r6 += r8
	r7 = r6
	r7 += 4096
	if r3 s> r4 goto LBB0_60
	r7 = r6
LBB0_60:
	r7 += r2
	r8 = r5
	if r3 s> r4 goto LBB0_62
	r7 += 32768
LBB0_62:
	r0 = r7
	r0 += 65536
	r5 = *(u64 *)(r10 - 8)
	if r3 > r4 goto LBB0_64
	r0 = r7
LBB0_64:
	r2 = *(u64 *)(r10 - 16)
	r0 += r2
	if r3 > r4 goto LBB0_66
	r0 += 524288
LBB0_66:
	r2 = 1048576
	r6 = 1048576
	if r3 == r1 goto LBB0_68
	r6 = 2097152
LBB0_68:
	r0 += r6
	r6 = r0
	r6 += 4194304
	if r1 s> r3 goto LBB0_70
	r6 = r0
LBB0_70:
	r6 += r9
	if r1 s> r3 goto LBB0_72
	r6 += 33554432
LBB0_72:
	r0 = r6
	r0 += 67108864
	if r1 > r3 goto LBB0_74
	r0 = r6
LBB0_74:
	r0 += r8
	if r1 > r3 goto LBB0_76
	r0 += 536870912
LBB0_76:
	r1 = r5
	r1 += 524288
	if r3 > -8 goto LBB0_78
	r1 = r5
LBB0_78:
	if r4 == 3 goto LBB0_80
	r2 = 2097152
LBB0_80:
	r1 += r2
	r2 = r1
	r2 += 4194304
	r3 = 4
	r5 = 3
	if r5 s> r4 goto LBB0_82
	r2 = r1
LBB0_82:
	r1 = r2
	r1 += 8388608
	if r4 s> 3 goto LBB0_84
	r1 = r2
LBB0_84:
	r2 = r1
	r2 += 16777216
	if r3 s> r4 goto LBB0_86
	r2 = r1
LBB0_86:
	r1 = r2
	r1 += 33554432
	if r4 s> 2 goto LBB0_88
	r1 = r2
LBB0_88:
	r2 = r1
	r2 += 67108864
	if r5 > r4 goto LBB0_90
	r2 = r1
LBB0_90:
	r1 = r2
	r1 += 134217728
	if r4 > 3 goto LBB0_92
	r1 = r2
LBB0_92:
	r2 = r1
	r2 += 268435456
	if r3 > r4 goto LBB0_94
	r2 = r1
LBB0_94:
	r1 = r2
	r1 += 536870912
	if r4 > 2 goto LBB0_96
	r1 = r2
LBB0_96:
	r2 = results ll
	*(u64 *)(r2 + 0) = r0
	*(u64 *)(r2 + 8) = r1
	r1 = flag ll
	r1 = *(u64 *)(r1 + 0)
	r2 = small ll
	r3 = *(u64 *)(r2 + 0)
	if r3 s> 1 goto LBB0_99
	r2 = 272
	if r3 == 0 goto LBB0_107
	if r3 == 1 goto LBB0_102
	goto LBB0_106
LBB0_102:
	r2 = 544
	goto LBB0_107
LBB0_99:
	if r3 == 2 goto LBB0_103
	if r3 == 3 goto LBB0_104
	if r3 == 4 goto LBB0_105
	goto LBB0_106
LBB0_105:
	r2 = 4224
	goto LBB0_107
LBB0_103:
	r2 = 1088
	goto LBB0_107
LBB0_104:
	r2 = 2176
	goto LBB0_107
LBB0_106:
	r2 = 8320
LBB0_107:
	r3 = 9
	if r1 == 0 goto LBB0_109
	r3 = 5
LBB0_109:
	r3 |= r2
	r1 = results ll
	*(u64 *)(r1 + 16) = r3
	r0 = 0
	exit
.Lfunc_end0:
	.size	branches, .Lfunc_end0-branches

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
	.globl	flag
	.p2align	3, 0x0
flag:
	.quad	1
	.size	flag, 8

	.type	small,@object
	.globl	small
	.p2align	3, 0x0
small:
	.quad	2
	.size	small, 8

	.type	results,@object
	.section	.bss,"aw",@nobits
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
	.addrsig_sym branches
	.addrsig_sym LICENSE
