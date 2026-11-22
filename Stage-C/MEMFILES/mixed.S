.section .text
.option rvc
.global _start
_start:
    c.li s0,0
    .option push
    .option norvc
    addi s1,zero,19
    .option pop
    c.sw s1,0(s0)
    c.lw a0,0(s0)
    c.addi a0,-1
    c.jal routine
    c.ebreak
routine:
    c.addi a0,3
    c.jr ra
