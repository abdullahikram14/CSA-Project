`timescale 1ns/1ps
module MEM_WB_Register #(
    parameter int N = 32,
    parameter int ADDRESS = 5
) (
    input logic rst,clk,
    input logic [N-1:0] MEM_mem_rd_in,
    input logic [N-1:0] MEM_alu_r_in,
    input logic [ADDRESS-1:0] MEM_rd_in,
    // control signals
    output logic [N-1:0] WB_mem_rd_out,     // Read data from memory 
    output logic [N-1:0] WB_alu_r_out,      // alu result 
    output logic [ADDRESS-1:0] WB_rd_out,    // destination register rd

    input logic MEM_regWrite,
    input logic MEM_memToReg,

    output logic WB_regWrite,
    output logic WB_memToReg

);
    always_ff @(posedge clk or posedge rst) 
    begin
        if(rst)
        begin
            WB_mem_rd_out <= 32'b0;
            WB_alu_r_out <= 32'b0;
            WB_rd_out <= 5'b0;

            WB_regWrite <= 1'b0;
            WB_memToReg <= 1'b0;
        end
        else
        begin
            WB_mem_rd_out <= MEM_mem_rd_in;
            WB_alu_r_out <= MEM_alu_r_in;
            WB_rd_out <= MEM_rd_in;

            WB_regWrite <= MEM_regWrite;
            WB_memToReg <= MEM_memToReg;

        end

    end
    
endmodule
