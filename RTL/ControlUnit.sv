`timescale 1ns / 1ps

module ControlUnit#(
    parameter oplen = 7,
    parameter aluopLen = 2
    )(
    input logic [oplen-1:0] opcode,
    output logic [aluopLen-1:0] aluop,
    output logic Branch,
    output logic MemRead,
    output logic MemtoReg,
    output logic MemWrite,
    output logic ALUSrc,
    output logic RegWrite
    );
    
    always_comb
    begin
        RegWrite = 0;
        ALUSrc = 0;
        MemRead = 0;
        MemWrite = 0;
        MemtoReg = 0;
        Branch = 0;
        aluop = 0;
        case(opcode)
            7'b0110011:
            begin
                RegWrite = 1;
                ALUSrc = 0;
                MemRead = 0;
                MemWrite = 0;
                MemtoReg = 0;
                Branch = 0;
                aluop = 2'b10;
            end
            7'b0010011:
            begin
                RegWrite = 1;
                ALUSrc = 1;
                MemRead = 0;
                MemWrite = 0;
                MemtoReg = 0;
                Branch = 0;
                // aluop = 2'b10;
                aluop = 2'b11;
            end
            7'b0000011:
            begin
                RegWrite = 1;
                ALUSrc = 1;
                MemRead = 1;
                MemWrite = 0;
                MemtoReg = 1;
                Branch = 0;
                aluop = 2'b00;
            end
            7'b0100011:
            begin
                RegWrite = 0;
                ALUSrc = 1;
                MemRead = 0;
                MemWrite = 1;
                MemtoReg = 0;
                Branch = 0;
                aluop = 2'b00;
            end
            7'b1100011:
            begin
                RegWrite = 0;
                ALUSrc = 0;
                MemRead = 0;
                MemWrite = 0;
                MemtoReg = 0;
                Branch = 1;
                aluop = 2'b01;
            end
            default:
            begin
                RegWrite = 0;
                ALUSrc = 0;
                MemRead = 0;
                MemWrite = 0;
                MemtoReg = 0;
                Branch = 0;
                aluop = 0;
            end
        endcase
    end
endmodule
