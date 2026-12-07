	.text
	.file	"external_call.c"
	.section	"tracepoint/syscalls/sys_enter_execve","ax",@progbits
	.globl	external_call
	.p2align	3
	.type	external_call,@function
external_call:
	call 5
	exit
.Lfunc_end0:
	.size	external_call, .Lfunc_end0-external_call

	.type	LICENSE,@object
	.section	license,"aw",@progbits
	.globl	LICENSE
LICENSE:
	.asciz	"GPL"
	.size	LICENSE, 4

	.addrsig
	.addrsig_sym external_call
	.addrsig_sym LICENSE
