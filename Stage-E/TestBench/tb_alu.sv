`timescale 1ns/1ps
module tb_alu;
    logic [31:0] a,b,y;
    logic [3:0] op;
    logic [2:0] f;
    logic take;
    ALU dut(f,op,a,b,y,take);
    task check(input integer operation,input logic [31:0] expect_y);
        op=operation; #1; if(y!==expect_y) $fatal(1,"op %0d got %h expected %h",op,y,expect_y);
    endtask
    initial begin
        a=32'h80000001; b=33; f=4;
        check(0,1); check(1,32'h80000021); check(2,32'h80000022);
        check(3,32'h80000020); check(4,2); check(5,32'h40000000);
        check(6,32'h7fffffe0); check(7,32'hc0000000); check(8,1); check(9,0);
        if(take!==1) $fatal(1,"signed BLT");
        f=6; #1; if(take!==0) $fatal(1,"unsigned BLTU");
        a='1; b=1; check(2,0);
        $display("PASS tb_alu"); $finish;
    end
endmodule
