.section .text
.option norvc
.global _start
_start:
    li t0,0x0102fe80
    li t1,0xff7f0102
    .insn r 0x0b,0,0,s0,t0,t1
    .insn r 0x0b,1,0,s1,t0,t1
    .insn r 0x0b,1,0,a0,t0,t1
    .insn r 0x0b,3,0,a1,x0,x0
    .insn r 0x0b,2,0,a2,x0,x0
    .insn r 0x0b,3,0,a3,x0,x0
    ebreak
