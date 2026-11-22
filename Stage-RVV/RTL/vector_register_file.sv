// Fixed VLEN=128. v0 is an ordinary vector register and also supplies mask bits.
module vector_register_file(
    input wire clk, rst, write_enable,
    input wire [4:0] vs1, vs2, vd, write_index,
    input wire [127:0] write_data,
    output wire [127:0] source1, source2, old_dest, mask
);
    reg [127:0] registers [0:31];

    assign source1 = registers[vs1];
    assign source2 = registers[vs2];
    assign old_dest = registers[vd];
    assign mask = registers[0];

    always @(posedge clk) begin
        if (rst)
            for (integer i=0; i<32; i=i+1)
                registers[i] <= 128'd0;
        else if (write_enable)
            registers[write_index] <= write_data;
    end
endmodule
