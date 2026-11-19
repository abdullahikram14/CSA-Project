`timescale 1ps/1ps
module ID_EX_Register#(
    parameter int PC = 4,
    parameter int N = 32
)(
    input logic clk,
    input logic rst,
    input logic [PC-1:0]ID_PC_in,
    input logic [N-1:0] ID_rd1_in,
    input logic [N-1:0] ID_rd2_in,
    input logic [63:0] ID_immediate_in,
    input logic [4:0] ID_rd_in,
    input logic [2:0] ID_f3_in,
    input logic [6:0] ID_f7_in,

    output logic [PC-1:0]ID_PC_out,
    output logic [N-1:0] ID_rd1_out,
    output logic [N-1:0] ID_rd2_out,
    output logic [63:0] ID_immediate_out,
    output logic [4:0] ID_rd_out,
    output logic [2:0] ID_f3_out,
    output logic [6:0] ID_f7_out
);
    always @(posedge clk or posedge rst) begin
        if(rst)
        begin
            ID_PC_out <= 32'b0;
            ID_rd1_out <= 32'b0;
            ID_f3_out <= 3'b0;
            ID_f7_out <= 7'b0;
        end
        
    end
endmodule