// Only retirement may modify architectural accumulator state.
module ai_accumulator(input wire clk, rst, commit_write,
                      input wire [31:0] commit_value, output reg [31:0] value);
    always @(posedge clk)
        if (rst) value <= 0;
        else if (commit_write) value <= commit_value;
endmodule
