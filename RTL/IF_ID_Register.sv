`timescale 1ns/1ps
module IF_ID_Register (
    // Global Clock and rst Signals
    input logic clk,
    input logic rst,

    // Inputs from the IF Stage (Wires coming out of the IF stage combinational logic)
    input logic [31:0] IF_PC_plus_4_in,    // PC + 4 from IF stage
    input logic [31:0] IF_Instruction_in,  // Instruction fetched from Instruction Memory
    input logic IF_ID_write,

    // Outputs to the ID Stage (The Registered values)
    output logic [31:0] ID_PC_plus_4_out,  // Registered PC + 4
    output logic [31:0] ID_Instruction_out // Registered Instruction
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) 
        begin
            // 1. rst/Clear the pipeline register contents
            // The PC + 4 is cleared to 0.
            ID_PC_plus_4_out <= 32'h0;

            // 2. The instruction is rst to a RISC-V NOP (addi x0, x0, 0).
            // This prevents illegal actions during rst/flush.
            ID_Instruction_out <= 32'h00000013;
        end 
        else if(IF_ID_write) 
        begin
            // 3. On the positive clock edge check for stall signal and update

            ID_PC_plus_4_out <= IF_PC_plus_4_in;
            ID_Instruction_out <= IF_Instruction_in;
        end
    end

endmodule
