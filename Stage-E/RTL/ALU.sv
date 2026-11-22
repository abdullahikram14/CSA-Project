`timescale 1ns/1ps
module ALU #(parameter ALUControlLen=4, parameter int n=32, f3len=3)(
    input logic [f3len-1:0] f3, input logic [ALUControlLen-1:0] ALUctrlInput,
    input logic [n-1:0] rs,rt, output logic [n-1:0] rd, output logic branchCond
);
    always_comb case(ALUctrlInput)
        0: rd=rs & rt;
        1: rd=rs | rt;
        2: rd=rs + rt;
        3: rd=rs ^ rt;
        4: rd=rs << rt[4:0];
        5: rd=rs >> rt[4:0];
        6: rd=rs - rt;
        7: rd=$signed(rs) >>> rt[4:0];
        8: rd=$signed(rs) < $signed(rt);
        9: rd=rs < rt;
        default: rd='0;
    endcase
    always_comb case(f3)
        0: branchCond=rs==rt;
        1: branchCond=rs!=rt;
        4: branchCond=$signed(rs)<$signed(rt);
        5: branchCond=$signed(rs)>=$signed(rt);
        6: branchCond=rs<rt;
        7: branchCond=rs>=rt;
        default: branchCond=0;
    endcase
endmodule
