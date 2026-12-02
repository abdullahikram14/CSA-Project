`timescale 1ns / 1ps

module mux2 #(
    parameter int WIDTH = 32
)(
    input  logic             sel,
    input  logic [WIDTH-1:0] in0,
    input  logic [WIDTH-1:0] in1,
    output logic [WIDTH-1:0] out
);

    always_comb
    begin
        if (sel == 1'b1)
        begin
            out = in1;
        end
        else
        begin
            out = in0;
        end
    end

endmodule