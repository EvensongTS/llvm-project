# REQUIRES: x86, aarch64
# RUN: rm -rf %t; mkdir %t
# RUN: llvm-mc -filetype=obj -triple=x86_64-apple-darwin %s -o %t/x86_64.o
# RUN: llvm-mc -filetype=obj -triple=arm64-apple-darwin %s -o %t/arm64.o

# RUN: %lld -lSystem -arch x86_64 -o %t/default %t/x86_64.o
# RUN: llvm-objdump --macho --private-headers %t/default | FileCheck %s -D#SIZE=0
# RUN: %lld -lSystem -arch x86_64 -o %t/x86_64 %t/x86_64.o -stack_size 0x4001000
# RUN: llvm-objdump --macho --private-headers %t/x86_64 | FileCheck %s -D#SIZE=0x4001000
# RUN: %lld -lSystem -arch arm64 -o %t/arm64 %t/arm64.o -stack_size 4000000
# RUN: llvm-objdump --macho --private-headers %t/arm64 | FileCheck %s -D#SIZE=0x4000000

# RUN: not %lld -lSystem -arch arm64 -o /dev/null %t/arm64.o -stack_size 4001000 2>&1 | FileCheck %s --check-prefix=ALIGN
# RUN: not %lld -dylib -lSystem -arch x86_64 -o /dev/null %t/x86_64.o -stack_size 4000000 2>&1 | FileCheck %s --check-prefix=DYLIB

# CHECK:      cmd LC_MAIN
# CHECK-NEXT: cmdsize 24
# CHECK-NEXT: entryoff
# CHECK-NEXT: stacksize [[#%d,SIZE]]

# ALIGN: error: -stack_size must be a multiple of the page size 0x4000
# DYLIB: error: -stack_size can only be used when creating executable files

.globl _main
_main:
