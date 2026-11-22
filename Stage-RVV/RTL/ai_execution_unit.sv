module ai_execution_unit(input wire [1:0] op, input wire [31:0] a,b,acc,
                         output reg [31:0] result);
    wire signed [31:0] dot;
    dot_product_unit packed_mac(a,b,dot);
    always @* case (op)
        2'd0: result=dot;
        2'd1: result=acc+dot; // Wrap modulo 2^32.
        2'd2: result=0;
        2'd3: result=acc;
    endcase
endmodule
