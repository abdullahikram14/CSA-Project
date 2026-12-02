`timescale 1ns / 1ps


module PC#(
    parameter int pclen = 32
    )(
    input logic clk,
    input logic rst,
    input logic [pclen-1:0] pc_next,
    output logic [pclen-1:0] pc
    );
    
    always_ff@(posedge clk)
    begin
        if (rst)
        begin
            pc <= 0;
        end
        else
        begin
            pc <= pc_next;
        end
    end
    
endmodule
