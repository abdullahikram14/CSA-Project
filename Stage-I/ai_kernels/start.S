.section .text.init
.global _start
_start:
    li sp,4096
    call main
    ebreak
1:  j 1b
