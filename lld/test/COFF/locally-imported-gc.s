# REQUIRES: x86
# RUN: llvm-mc -triple=x86_64-windows-msvc %s -filetype=obj -o %t.obj
# RUN: lld-link -entry:main -opt:ref -ignore:4217 -out:%t.exe %t.obj -lldmap:- | FileCheck %s

## A function that is used only through __imp_ stays, and so does what it uses.
## Nothing keeps the function "unused".

# CHECK-NOT: unused
# CHECK:     main
# CHECK:     used
# CHECK:     callee
# CHECK-NOT: unused

	.section .text,"xr",one_only,main
	.globl main
main:
	callq *__imp_used(%rip)
	retq

	.section .text,"xr",one_only,used
	.globl used
used:
	jmp callee

	.section .text,"xr",one_only,callee
	.globl callee
callee:
	retq

	.section .text,"xr",one_only,unused
	.globl unused
unused:
	callq *__imp_callee(%rip)
	retq
