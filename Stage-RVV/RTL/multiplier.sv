module multiplier(
    input wire [2:0] funct3,
    input wire [31:0] lhs, rhs,
    output wire [31:0] result
);
    // Zero-extend unsigned operands independently before signed multiplication.
    wire signed [32:0] a = {(funct3 != 3 && lhs[31]), lhs};
    wire signed [32:0] b = {(funct3 == 1 && rhs[31]), rhs};
    wire signed [65:0] product = a * b;
    assign result = funct3 == 0 ? product[31:0] : product[63:32];
endmodule
