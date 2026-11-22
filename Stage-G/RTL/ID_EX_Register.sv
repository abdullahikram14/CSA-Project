`timescale 1ps/1ps
module ID_EX_Register#(
    parameter int PC = 32,
    parameter int N = 32,
    parameter int F7 = 7,
    parameter int F3 = 3,
    parameter int IMM = 32,
    parameter int ADDRESS = 5,
    parameter PAYLOAD_WIDTH=1
)(
    input logic clk,
    input logic rst,
    input logic [PC-1:0]ID_PC_in,
    input logic [N-1:0] ID_rd1_in,
    input logic [N-1:0] ID_rd2_in,
    input logic [IMM-1:0] ID_immediate_in,
    input logic [F3-1:0] ID_f3_in,
    input logic [F7-1:0] ID_f7_in,
    input logic [ADDRESS-1:0] ID_rd_in,

    output logic [PC-1:0]EX_PC_out,
    output logic [N-1:0] EX_rd1_out,
    output logic [N-1:0] EX_rd2_out,
    output logic [IMM-1:0] EX_immediate_out,
    output logic [ADDRESS-1:0] EX_rd_out,
    output logic [F3-1:0] EX_f3_out,
    output logic [F7-1:0] EX_f7_out,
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
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            EX_PC_out <= 32'b0;
            EX_rd1_out <= 32'b0;
            EX_f3_out <= 3'b0;
            EX_f7_out <= 7'b0;
            EX_rd2_out <= 32'b0;
            EX_immediate_out <= 32'b0;
            EX_rd_out <= 5'b0;

        end else if (clear_packet) begin
            EX_PC_out <= 32'b0;
            EX_rd1_out <= 32'b0;
            EX_f3_out <= 3'b0;
            EX_f7_out <= 7'b0;
            EX_rd2_out <= 32'b0;
            EX_immediate_out <= 32'b0;
            EX_rd_out <= 5'b0;

        end else if (!hold) begin
            EX_PC_out <= ID_PC_in;
            EX_rd1_out <= ID_rd1_in;
            EX_f3_out <= ID_f3_in;
            EX_f7_out <= ID_f7_in;
            EX_rd2_out <= ID_rd2_in;
            EX_immediate_out <= ID_immediate_in;
            EX_rd_out <= ID_rd_in;
        end
        
    end
endmodule
