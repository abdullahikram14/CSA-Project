`timescale 1ns/1ps
module ID_EX_Register#(
    parameter int PC = 32,
    parameter int N = 32,
    parameter int F7 = 7,
    parameter int F3 = 3,
    parameter int IMM = 32,
    parameter int ADDRESS = 5
)(
    input logic clk,
    input logic rst,
    input logic [PC-1:0]ID_PC_in,
    // read data 1 and 2 from regsiter file 
    input logic [N-1:0] ID_rd1_in,
    input logic [N-1:0] ID_rd2_in,
    input logic [IMM-1:0] ID_immediate_in,
    input logic [F3-1:0] ID_f3_in,
    input logic [F7-1:0] ID_f7_in,
    // destination register address forwarded 
    input logic [ADDRESS-1:0] ID_rd_in,
    // input control signals 
    input logic ID_regWrite,
    input logic ID_aluSrc,
    input logic ID_memRead,
    input logic ID_memWrite,
    input logic ID_memToReg,
    input logic ID_branch,
    input logic [1:0 ]ID_aluOp,


    // rs1,rs2 signals for forwarding unit 
    input logic [ADDRESS-1:0] ID_rs1_in,
    input logic [ADDRESS-1:0] ID_rs2_in,


    // output control signals 
    output logic [PC-1:0]EX_PC_out,
    output logic [N-1:0] EX_rd1_out,
    output logic [N-1:0] EX_rd2_out,
    output logic [IMM-1:0] EX_immediate_out,
    output logic [ADDRESS-1:0] EX_rd_out,
    output logic [F3-1:0] EX_f3_out,
    output logic [F7-1:0] EX_f7_out,

    output logic EX_regWrite,
    output logic EX_aluSrc,
    output logic EX_memRead,
    output logic EX_memWrite,
    output logic EX_memToReg,
    output logic EX_branch,
    output logic [1:0] EX_aluOp,
    // rs1,rs2 signals for forwarding unit
    output logic [ADDRESS-1:0] EX_rs1_out,
    output logic [ADDRESS-1:0] EX_rs2_out
);
    always @(posedge clk or posedge rst) begin
        if(rst)
        begin
            EX_PC_out <= 32'b0;
            EX_rd1_out <= 32'b0;
            EX_f3_out <= 3'b0;
            EX_f7_out <= 7'b0;
            EX_rd2_out <= 32'b0;
            EX_immediate_out <= 32'b0;
            EX_rd_out <= 5'b0;
            EX_rs1_out <= 5'b0;
            EX_rs2_out <= 5'b0;

            EX_regWrite <= 1'b0;
            EX_aluSrc <= 1'b0;
            EX_memRead <= 1'b0;
            EX_memWrite <= 1'b0;
            EX_memToReg <= 1'b0;
            EX_branch <= 1'b0;
            EX_aluOp <= 1'b0;
            
            

        end
        else
        begin
            EX_PC_out <= ID_PC_in;
            EX_rd1_out <= ID_rd1_in;
            EX_f3_out <= ID_f3_in;
            EX_f7_out <= ID_f7_in;
            EX_rd2_out <= ID_rd2_in;
            EX_immediate_out <= ID_immediate_in;
            EX_rd_out <= ID_rd_in;
            EX_rs1_out <= ID_rs1_in;
            EX_rs2_out <= ID_rs2_in;
            // control signal assignment
            EX_regWrite <= ID_regWrite;
            EX_aluSrc <= ID_aluSrc;
            EX_memRead <= ID_memRead;
            EX_memWrite <= ID_memWrite;
            EX_memToReg <= ID_memToReg;
            EX_branch <= ID_branch;
            EX_aluOp <= ID_aluOp;
        end
        
    end
endmodule
