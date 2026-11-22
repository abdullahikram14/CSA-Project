module divider(
    input wire clk, rst, start,
    input wire [2:0] funct3,
    input wire [31:0] lhs, rhs,
    output reg busy, done,
    output reg [31:0] result
);
    reg [31:0] quotient, denominator, remainder_q;
    reg [5:0] count;
    reg negative, want_remainder;
    wire is_signed = !funct3[0];
    wire [32:0] shifted = {remainder_q, quotient[31]};
    wire subtract = shifted >= {1'b0, denominator};
    wire [31:0] remainder_next = subtract ? shifted - denominator : shifted;
    wire [31:0] quotient_next = {quotient[30:0],subtract};
    wire [31:0] magnitude = want_remainder ? remainder_next : quotient_next;
    always @(posedge clk) begin
        if (rst) begin
            busy <= 0; done <= 0; result <= 0; count <= 0;
        end else begin
            done <= 0;
            if (busy) begin
                quotient <= quotient_next;
                remainder_q <= remainder_next;
                count <= count - 1'b1;
                if (count == 1) begin
                    busy <= 0; done <= 1;
                    result <= negative ? -magnitude : magnitude;
                end
            end else if (start) begin
                if (rhs == 0) begin
                    result <= funct3[1] ? lhs : 32'hffff_ffff;
                    done <= 1;
                end else begin
                    busy <= 1;
                    count <= 32;
                    quotient <= is_signed && lhs[31] ? -lhs : lhs;
                    denominator <= is_signed && rhs[31] ? -rhs : rhs;
                    remainder_q <= 0;
                    want_remainder <= funct3[1];
                    negative <= is_signed && (funct3[1] ? lhs[31] : lhs[31] ^ rhs[31]);
                end
            end
        end
    end
endmodule
