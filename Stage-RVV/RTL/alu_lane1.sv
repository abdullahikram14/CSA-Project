// Issue supplies only OP, OP-IMM, LUI and AUIPC. Illegal encodings still trap.
module alu_lane1(input wire [31:0] insn,pc,a,b,input wire [2:0] bytes,
    output wire [31:0] value,output wire writes,illegal);
    wire [31:0] addr,next_pc;wire load,store,taken,env,bad;
    integer_execute execute(insn,pc,a,b,bytes,value,addr,next_pc,writes,load,store,taken,bad,env);
    assign illegal=bad || !(insn[6:0]==7'h33 || insn[6:0]==7'h13 ||
        insn[6:0]==7'h37 || insn[6:0]==7'h17);
endmodule
