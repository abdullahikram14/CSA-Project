`timescale 1ps/1ps
module MEM_WB_Register #(
    parameter int N = 32,
    parameter int ADDRESS = 5, parameter PAYLOAD_WIDTH=1
) (
    input logic rst,clk,
    input logic [N-1:0] MEM_mem_rd_in,
    input logic [N-1:0] MEM_alu_r_in,
    input logic [ADDRESS-1:0] MEM_rd_in,

    output logic [N-1:0] WB_mem_rd_out,
    output logic [N-1:0] WB_alu_r_out,
    output logic [ADDRESS-1:0] WB_rd_out,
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
            WB_mem_rd_out <= 32'b0;
            WB_alu_r_out <= 32'b0;
            WB_rd_out <= 5'b0;
        end else if (clear_packet) begin
            WB_mem_rd_out <= 32'b0;
            WB_alu_r_out <= 32'b0;
            WB_rd_out <= 5'b0;
        end else if (!hold) begin
            WB_mem_rd_out <= MEM_mem_rd_in;
            WB_alu_r_out <= MEM_alu_r_in;
            WB_rd_out <= MEM_rd_in;
        end

    end
    
endmodule
