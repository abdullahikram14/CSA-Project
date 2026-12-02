`timescale 1ns / 1ps

module ALU#(
    parameter ALUControlLen = 4,
    parameter int n = 32,
    parameter int f3len = 3
    )(
    input logic [f3len-1:0] f3,
    input logic [ALUControlLen-1:0] ALUctrlInput,
    input logic [n-1:0] rs,
    input logic [n-1:0] rt,
    output logic [n-1:0] rd,    // alu out
    output logic branchCond
    );
    logic zero;
    logic lt;
    logic ltu;
    
    always_comb
    begin
        case(ALUctrlInput)
        4'b0000:
        begin
            rd = rs & rt;
        end
        4'b0001:
        begin
            rd = rs | rt;
        end
        4'b0010:
        begin
            rd = rs + rt;
        end
        4'b0110:
        begin
            rd = rs - rt;
        end
        default:
        begin
            rd = 0;
        end
        endcase
    end
    
    assign zero = (rd == 32'd0);
    assign lt = ($signed(rs) < $signed(rt));
    assign ltu = (rs < rt);
    
    always_comb
    begin
        case(f3)
            3'b000: branchCond = zero;   
            3'b001: branchCond = ~zero;  
            3'b100: branchCond = lt;     
            3'b101: branchCond = ~lt;    
            3'b110: branchCond = ltu;    
            3'b111: branchCond = ~ltu;   
            default: branchCond = 1'b0;
        endcase
    end
    
endmodule