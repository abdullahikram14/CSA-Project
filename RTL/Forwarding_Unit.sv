`timescale 1ns/1ps
module Forwarding_Unit #(
    parameter int ADDRESS = 5
)(
    input logic [ADDRESS-1:0] EX_ra1,
    input logic [ADDRESS-1:0] EX_ra2,
    input logic [ADDRESS-1:0] MEM_rd,
    input logic [ADDRESS-1:0] WB_rd,
    // control signals 
    input logic MEM_regWrite,
    input logic WB_regWrite,
    // select line for forwarding muxes
    output logic [1:0]forwardA,
    output logic [1:0] forwardB

);
always_comb 
begin
    forwardA = 2'b00;
    if(MEM_regWrite && (MEM_rd != 0) && (MEM_rd == EX_ra1))
    begin
        forwardA = 2'b10;
    end
    else if(WB_regWrite && (WB_rd != 0) && (WB_rd == EX_ra1))
    begin
        forwardA = 2'b01;
    end
    forwardB = 2'b00;
    if(MEM_regWrite && (MEM_rd != 0) && (MEM_rd == EX_ra2))
    begin
        forwardB = 2'b10;
    end
    else if(WB_regWrite && (WB_rd != 0) && (WB_rd == EX_ra2))
    begin
        forwardB = 2'b01;
    end
    
end

endmodule
