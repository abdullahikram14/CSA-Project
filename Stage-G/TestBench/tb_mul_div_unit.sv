`timescale 1ns/1ps
module tb_mul_div_unit;
  reg clk=0,rst=1,s=0;always #5 clk=~clk;
  reg [2:0] f; reg [31:0] a,b;wire busy,done;wire [31:0] y;
  mul_div_unit dut(clk,rst,s,f,a,b,busy,done,y);
  initial begin
    @(negedge clk);rst=0;s=1;f=0;a=9;b=9;@(negedge clk);
    if(!done || y!==81)$fatal(1,"multiply handshake");
    f=5;a=65;b=8;@(negedge clk);s=0;
    if(!busy || done)$fatal(1,"divider admission");
    s=1;f=0;a=10;b=10;@(negedge clk);s=0;
    repeat(31) @(negedge clk);
    if(!done || y!==8)$fatal(1,"busy unit accepted second request");
    @(negedge clk);if(done || busy)$fatal(1,"duplicate completion");
    $display("PASS tb_mul_div_unit");$finish;
  end
endmodule
