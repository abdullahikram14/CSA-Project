module dot_product_unit(input wire [31:0] a,b, output wire signed [31:0] dot);
    wire [63:0] p;
    int8_multiplier lanes(a,b,p);
    assign dot = $signed(p[15:0]) + $signed(p[31:16]) +
                 $signed(p[47:32]) + $signed(p[63:48]);
endmodule
