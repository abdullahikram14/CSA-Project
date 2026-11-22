// Full integer lane retains branch, memory and jump controls.
module alu_lane0(input wire [31:0] insn,pc,a,b,input wire [2:0] bytes,
    output wire [31:0] value,addr,next_pc, output wire writes,load,store,taken,illegal,env);
    integer_execute execute(insn,pc,a,b,bytes,value,addr,next_pc,writes,load,store,taken,illegal,env);
endmodule
