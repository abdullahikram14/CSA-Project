`timescale 1ns / 1ps

module imm_generator#(
    parameter int immlen = 12,
    parameter int n =32
    )(
    input logic [immlen-1:0] imm,
    output logic [n-1:0] ri
    );
    
    always_comb
    begin
        ri = {{(n- immlen){imm[immlen-1]}}, imm};
    end     
    
endmodule
