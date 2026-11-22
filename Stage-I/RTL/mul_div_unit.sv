module mul_div_unit(
    input wire clk, rst, start,
    input wire [2:0] funct3,
    input wire [31:0] lhs, rhs,
    output wire busy, done,
    output wire [31:0] result
);
    wire [31:0] product, division;
    reg [31:0] product_q;
    reg product_done;
    wire div_busy, div_done;
    multiplier mul(funct3,lhs,rhs,product);
    divider divu(clk,rst,start && !busy && funct3[2],funct3,lhs,rhs,div_busy,div_done,division);
    always @(posedge clk) begin
        if (rst) product_done <= 0;
        else begin
            product_done <= start && !busy && !funct3[2];
            if (start && !busy && !funct3[2]) product_q <= product;
        end
    end
    assign busy = div_busy;
    assign done = product_done || div_done;
    assign result = product_done ? product_q : division;
endmodule
