`timescale 1ns/1ps
module EX_MEM_Register #(
    parameter int N = 32,
    parameter int PC = 32,
    parameter int ADDRESS = 5,
    parameter int F3 = 3
)(
    input logic clk, rst,
    input logic [PC-1:0]EX_pc_in ,
    input logic [N-1:0] EX_alu_result_in,
    input logic EX_zero_in,
    input logic [N-1:0] EX_rd2_in,
    input logic [ADDRESS-1:0] EX_rd_in,
    input logic [F3-1:0] EX_f3_in,
    //control signals
    input logic EX_regWrite,
    input logic EX_memRead,
    input logic EX_memWrite,
    input logic EX_memToReg,
    input logic EX_branch,

    output logic [PC-1:0] MEM_pc_out ,
    output logic [N-1:0] MEM_alu_result_out,
    output logic MEM_zero_out,
    output logic [N-1:0] MEM_rd2_out,        // read data 2 out of reg file
    output logic [ADDRESS-1:0] MEM_rd_out,    // Destination register rd
    output logic [F3-1:0] MEM_f3_out,

    output logic MEM_regWrite,
    output logic MEM_memRead,
    output logic MEM_memWrite,
    output logic MEM_memToReg,
    output logic MEM_branch
);
    always_ff @(posedge clk or posedge rst) 
    begin
        if(rst)
        begin
            MEM_alu_result_out <= 32'b0;
            MEM_pc_out <= 32'b0;
            MEM_zero_out <= 1'b0;
            MEM_rd2_out <= 32'b0;
            MEM_rd_out <= 5'b0; 
            MEM_f3_out <= 3'b0;
            //control signal assignment
            MEM_regWrite <= 1'b0;
            MEM_memRead <= 1'b0;
            MEM_memWrite <= 1'b0;
            MEM_memToReg <= 1'b0;
            MEM_branch <= 1'b0;
        end
        else
        begin
            MEM_alu_result_out <= EX_alu_result_in;
            MEM_pc_out <= EX_pc_in;
            MEM_zero_out <= EX_zero_in;
            MEM_rd2_out <= EX_rd2_in;
            MEM_rd_out <= EX_rd_in;
            MEM_f3_out <= EX_f3_in;
            //control signal assignment
            MEM_regWrite <= EX_regWrite;
            MEM_memRead <= EX_memRead;
            MEM_memWrite <= EX_memWrite;
            MEM_memToReg <= EX_memToReg;
            MEM_branch <= EX_branch;
        end
        
    end

    
endmodule
