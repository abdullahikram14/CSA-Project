module fp_register_file(
    input wire clk, wr_en,
    input wire [4:0] wr_addr,
    input wire [31:0] wr_data,
    input wire [4:0] rs1,rs2,rs3,
    output wire [31:0] src1,src2,src3
);
    // f0 is architectural storage; unlike x0 it has no special value.
    reg [31:0] regs [0:31];
    always @(posedge clk) if (wr_en) regs[wr_addr] <= wr_data;
    assign src1 = regs[rs1];
    assign src2 = regs[rs2];
    assign src3 = regs[rs3];
endmodule
