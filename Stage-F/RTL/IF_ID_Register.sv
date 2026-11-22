`timescale 1ps/1ps
module IF_ID_Register #(parameter PAYLOAD_WIDTH=1) (
    input logic clk,
    input logic rst,
    input logic [31:0] IF_PC_plus_4_in,
    input logic [31:0] IF_Instruction_in,
    output logic [31:0] ID_PC_plus_4_out,
    output logic [31:0] ID_Instruction_out,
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
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ID_PC_plus_4_out <= 32'h0;
            ID_Instruction_out <= 32'h00000013;
        end else if (clear_packet) begin
            ID_PC_plus_4_out <= 32'h0;
            ID_Instruction_out <= 32'h00000013;
        end else if (!hold) begin

            ID_PC_plus_4_out <= IF_PC_plus_4_in;
            ID_Instruction_out <= IF_Instruction_in;
        end
    end

endmodule
