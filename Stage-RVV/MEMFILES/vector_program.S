.section .text
.option norvc
.global _start
_start:
    li s0,0
    li t1,0x7f80ff01
    sw t1,0(s0)

    vsetivli t0,4,e8,m1,tu,mu
    vle8.v v1,(s0)
    vmv.v.i v2,1
    vadd.vv v3,v1,v2
    addi s1,s0,4
    vse8.v v3,(s1)
    lw a1,0(s1)
    csrr a2,vl
    csrr a3,vlenb

    li t2,1
    csrw vstart,t2
    csrr a6,vstart
    vadd.vi v3,v3,-1
    vse8.v v3,(s1)
    lw a4,0(s1)
    csrr a5,vstart

    # Out-of-subset LMUL sets vill and zero length. The next vector op traps.
    vsetivli t0,4,e32,m2,ta,ma
    csrr a7,vtype
    vadd.vv v2,v1,v3
    addi s2,zero,7
