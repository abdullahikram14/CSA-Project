`timescale 1ns / 1ps


module ALUControl#(
    parameter aluoplen = 2,
    parameter f3len = 3,
    parameter f7len = 7,
    parameter ALUControlLen = 4
    )(
    input logic [aluoplen-1:0] aluop,
    input logic [f3len-1:0] f3,
    input logic [f7len-1:0] f7,
    output logic [ALUControlLen-1:0] ALUctrlInput
    );
    
    always_comb
    begin
        ALUctrlInput = 4'b0010;
        case(aluop)
        2'b00:
        begin
            ALUctrlInput = 4'b0010;
        end
        2'b01:
        begin
            ALUctrlInput = 4'b0110;
        end
        2'b10:
        begin
            if (f3 == 3'b000)
            begin
                if (f7 == 7'b0000000)
                begin ALUctrlInput = 4'b0010; end
                else
                begin ALUctrlInput = 4'b0110; end
            end
            else if (f3 == 3'b111)
            begin
                if (f7 == 7'b0000000)
                begin ALUctrlInput = 4'b0000; end
            end
            else if(f3 == 3'b110)
            begin
                if (f7 == 7'b0000000)
                begin ALUctrlInput = 4'b0001; end
            end
        end
        2'b11:
        begin
            if (f3 == 3'b000)
                begin
                    ALUctrlInput = 4'b0010; // ADDI
                end
                else if (f3 == 3'b111)
                begin
                    ALUctrlInput = 4'b0000; // ANDI
                end
                else if (f3 == 3'b110)
                begin
                    ALUctrlInput = 4'b0001; // ORI
                end
        end    
        
        default: ALUctrlInput = 4'b0010;
        endcase
    end       
    
endmodule
