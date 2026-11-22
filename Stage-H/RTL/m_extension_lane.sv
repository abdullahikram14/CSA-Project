// Serializing OP/M instructions drain older work before entering EX. Hold
// the packet until a single matching unit response can advance to MEM.
module m_extension_lane(input wire clk,rst,valid,input wire [31:0] insn,lhs,rhs,
    output wire claimed,waiting,output wire [31:0] result);
    assign claimed=insn[6:0]==7'h33 && insn[31:25]==7'b0000001;
    wire busy,done;
    mul_div_unit arithmetic(clk,rst,valid && claimed && !busy && !done,
                            insn[14:12],lhs,rhs,busy,done,result);
    assign waiting=claimed && !done;
endmodule
