// Signed products are widened before the four lanes are summed.
module int8_multiplier(input wire [31:0] a, b, output wire [63:0] products);
    genvar i;
    for (i=0; i<4; i=i+1) begin : lane
        wire signed [7:0] x = a[8*i +: 8];
        wire signed [7:0] y = b[8*i +: 8];
        assign products[i*16 +: 16] = x * y;
    end
endmodule
