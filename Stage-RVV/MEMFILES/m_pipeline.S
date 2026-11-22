.text
.option norvc
addi x1,x0,-20
addi x2,x0,3
mul x3,x1,x2
div x4,x1,x2
rem x5,x1,x2
add x6,x3,x4
divu x7,x1,x0
rem x8,x1,x0
mulh x9,x1,x2
mulhsu x10,x1,x2
mulhu x11,x1,x2
divu x12,x1,x2
remu x13,x1,x2
sw x6,0(x0)
lw x14,0(x0)
ebreak
addi x15,x0,9
