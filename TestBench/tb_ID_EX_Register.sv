`timescale 1ps/1ps
module tb_ID_EX_Register;
    logic rst;
    logic clk;

    parameter int PC = 32;
    parameter int N = 32;
    parameter int F7 = 7;
    parameter int F3 = 3;
    parameter int IMM = 32;
    parameter int ADDRESS = 5;

    logic [PC-1:0]ID_PC_in;
    logic [N-1:0] ID_rd1_in;
    logic [N-1:0] ID_rd2_in;
    logic [IMM-1:0] ID_immediate_in;
    logic [F3-1:0] ID_f3_in;
    logic [F7-1:0] ID_f7_in;
    logic [ADDRESS-1:0] ID_rd_in;

    logic [PC-1:0]EX_PC_out;
    logic [N-1:0] EX_rd1_out;
    logic [N-1:0] EX_rd2_out;
    logic [IMM-1:0] EX_immediate_out;
    logic [ADDRESS-1:0] EX_rd_out;
    logic [F3-1:0] EX_f3_out;
    logic [F7-1:0] EX_f7_out;

    ID_EX_Register uut(
        .clk             (clk),
        .rst             (rst),
        .ID_PC_in        (ID_PC_in),
        .ID_rd1_in       (ID_rd1_in),
        .ID_rd2_in       (ID_rd2_in),
        .ID_immediate_in (ID_immediate_in),
        .ID_f3_in        (ID_f3_in),
        .ID_f7_in        (ID_f7_in),
        .ID_rd_in        (ID_rd_in),
        .EX_PC_out       (EX_PC_out),
        .EX_rd1_out      (EX_rd1_out),
        .EX_rd2_out      (EX_rd2_out),
        .EX_immediate_out(EX_immediate_out),
        .EX_rd_out       (EX_rd_out),
        .EX_f3_out       (EX_f3_out),
        .EX_f7_out       (EX_f7_out)
    );
    initial
    begin
        clk = 0;
        forever #5 clk =~clk;
    end
    initial begin
        rst = 1'b1;
        #10;
        rst = 1'b0;
        #10;
        ID_f3_in = 3'b101;
        ID_f7_in = 7'b1010101;
        ID_immediate_in = 32'h0000_123A;
        ID_PC_in = 32'h0000_0008;
        ID_rd1_in = 32'h0000_123B;
        ID_rd2_in = 32'h0000_123B;
        ID_rd_in = 5'b00011;
        #10;
        rst = 1'b1;
        #10;
        $finish;
    end

endmodule