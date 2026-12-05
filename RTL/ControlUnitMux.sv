`timescale 1ns/1ps
module ControlUnitMux #(
    parameter aluopLen = 2
)(
    input logic stallSel,
    input logic [aluopLen-1:0] aluop_in,
    input logic Branch_in,
    input logic MemRead_in,
    input logic MemtoReg_in,
    input logic MemWrite_in,
    input logic ALUSrc_in,
    input logic RegWrite_in,
    // output signals
    output logic [aluopLen-1:0] aluop_out,
    output logic Branch_out,
    output logic MemRead_out,
    output logic MemtoReg_out,
    output logic MemWrite_out,
    output logic ALUSrc_out,
    output logic RegWrite_out
);
always_comb 
begin
    
    if(stallSel == 1)
    begin
        aluop_out = 1'b0;
        Branch_out = 1'b0; 
        MemRead_out = 1'b0;
        MemtoReg_out = 1'b0;
        MemWrite_out = 1'b0;
        ALUSrc_out = 1'b0;
        RegWrite_out = 1'b0;
    end 
    else   
    begin
        aluop_out = aluop_in;
        Branch_out = Branch_in; 
        MemRead_out = MemRead_in;
        MemtoReg_out = MemtoReg_in;
        MemWrite_out = MemWrite_in;
        ALUSrc_out = ALUSrc_in;
        RegWrite_out = RegWrite_in;
    end
end
endmodule
