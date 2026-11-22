`timescale 1ps/1ps
module EX_MEM_Register #(
    parameter int N = 32,
    parameter int PC = 32,
    parameter ADDRESS = 5,
    parameter PAYLOAD_WIDTH=1
)(
    input logic clk, rst,
    input logic [PC-1:0]EX_pc_in ,
    input logic [N-1:0] EX_alu_result_in,
    input logic EX_zero_in,
    input logic [N-1:0] EX_rd2_in,
    input logic [ADDRESS-1:0] EX_rd_in,

    output logic [PC-1:0] MEM_pc_out ,
    output logic [N-1:0] MEM_alu_result_out,
    output logic MEM_zero_out,
    output logic [N-1:0] MEM_rd2_out,
    output logic [ADDRESS-1:0] MEM_rd_out,
    input wire stall, flush, valid_in,
    input wire [PAYLOAD_WIDTH-1:0] payload_in,
    output reg valid_out,
    output reg [PAYLOAD_WIDTH-1:0] payload_out
);
    // Flush takes precedence over backpressure. Legacy unconnected controls are inactive.
    wire hold = (stall === 1'b1);
    wire clear_packet = (flush === 1'b1);
    always @(posedge clk or posedge rst) begin
        if (rst) begin valid_out <= 0; payload_out <= 0; end
        else if (clear_packet) begin valid_out <= 0; payload_out <= 0; end
        else if (!hold) begin valid_out <= valid_in; payload_out <= payload_in; end
    end
    always_ff @(posedge clk or posedge rst) 
    begin
        if (rst) begin
            MEM_alu_result_out <= 32'b0;
             MEM_pc_out <= 32'b0;
            MEM_zero_out <= 1'b0;
            MEM_rd2_out <= 32'b0;
            MEM_rd_out <= 5'b0; 
        end else if (clear_packet) begin
            MEM_alu_result_out <= 32'b0;
             MEM_pc_out <= 32'b0;
            MEM_zero_out <= 1'b0;
            MEM_rd2_out <= 32'b0;
            MEM_rd_out <= 5'b0; 
        end else if (!hold) begin
            MEM_alu_result_out <= EX_alu_result_in;
             MEM_pc_out <= EX_pc_in;
            MEM_zero_out <= EX_zero_in;
            MEM_rd2_out <= EX_rd2_in;
            MEM_rd_out <= EX_rd_in;
        end
        
    end

    
endmodule
