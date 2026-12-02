`timescale 1ps/1ps
module tb_EX_MEM_Register;
    parameter int N = 32;
    parameter int PC = 32;
    parameter ADDRESS = 5;
    logic clk;
    logic rst;
    logic [PC-1:0]EX_pc_in ;
    logic [N-1:0] EX_alu_result_in;
    logic EX_zero_in;
    logic [N-1:0] EX_rd2_in;
    logic [ADDRESS-1:0] EX_rd_in;
    logic [PC-1:0] MEM_pc_out ;
    logic [N-1:0] MEM_alu_result_out;
    logic MEM_zero_out;
    logic [N-1:0] MEM_rd2_out;        // read data 2 out of reg file
    logic [ADDRESS-1:0] MEM_rd_out;
    EX_MEM_Register uut (
        .clk               (clk),
        .rst               (rst),
        .EX_pc_in          (EX_pc_in),
        .EX_alu_result_in  (EX_alu_result_in),
        .EX_zero_in        (EX_zero_in),
        .EX_rd2_in         (EX_rd2_in),
        .EX_rd_in          (EX_rd_in),
        .MEM_pc_out        (MEM_pc_out),
        .MEM_alu_result_out(MEM_alu_result_out),
        .MEM_zero_out      (MEM_zero_out),
        .MEM_rd2_out       (MEM_rd2_out),
        .MEM_rd_out        (MEM_rd_out)
    );
    initial 
    begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    initial
    begin
        rst = 1'b1;
        #10;
        rst = 1'b0;
        #10;
        EX_pc_in =  32'h0000_0008;
        EX_alu_result_in = 32'h0000_563D;
        EX_zero_in = 1'b1;
        EX_rd2_in = 32'h0000_123B;
        EX_rd_in = 5'b00011;
        #10;
        rst = 1'b1;
        #10;
        $finish;
    end
endmodule