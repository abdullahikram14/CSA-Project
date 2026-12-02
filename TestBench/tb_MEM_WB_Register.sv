`timescale 1ps/1ps
module tb_MEM_WB_Register;
    parameter int N = 32;
    parameter int ADDRESS = 5;

    logic rst;
    logic clk;
    logic [N-1:0] MEM_mem_rd_in;
    logic [N-1:0] MEM_alu_r_in;
    logic [ADDRESS-1:0] MEM_rd_in;

    logic [N-1:0] WB_mem_rd_out;     // Read data from memory 
    logic [N-1:0] WB_alu_r_out;      // alu result 
    logic [ADDRESS-1:0] WB_rd_out;    // destination register rd

    MEM_WB_Register uut(
        .rst          (rst),
        .clk          (clk),
        .MEM_mem_rd_in(MEM_mem_rd_in),
        .MEM_alu_r_in (MEM_alu_r_in),
        .MEM_rd_in    (MEM_rd_in),
        .WB_mem_rd_out(WB_mem_rd_out),
        .WB_alu_r_out (WB_alu_r_out),
        .WB_rd_out    (WB_rd_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    initial begin
        rst = 1'b1;
        #10;
        rst = 1'b0;
        // #10;

        MEM_mem_rd_in = 32'h0000_000C;
        MEM_alu_r_in = 32'h0000_563D;
        MEM_rd_in = 5'b00011;
        #10;
        rst = 1'b1;
        #10;
        $finish;
    end
endmodule