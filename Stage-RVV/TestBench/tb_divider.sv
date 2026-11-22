`timescale 1ns/1ps
module tb_divider;
  reg clk=0,rst=1,s=0;always #5 clk=~clk;
  reg [2:0] f; reg [31:0] a,b; wire busy,done;wire [31:0] y;
  divider d(clk,rst,s,f,a,b,busy,done,y);
  task check(input [2:0] op,input [31:0] x,z,expected);
    integer cycles;
    begin
      @(negedge clk);f=op;a=x;b=z;s=1;
      @(negedge clk);s=0;a=0;b=0;cycles=0;
      while(!done && cycles<34) begin @(negedge clk);cycles=cycles+1;end
      if(!done || y!==expected)$fatal(1,"divide f=%d x=%h z=%h got=%h expected=%h",op,x,z,y,expected);
    end
  endtask
  initial begin
    @(negedge clk);rst=0;
    check(4,-13,3,-4);check(6,-13,3,-1);check(4,13,-3,-4);check(6,13,-3,1);
    check(5,32'hffff_fffe,3,32'h5555_5554);check(7,32'hffff_fffe,3,2);
    check(4,32'h8000_0000,-1,32'h8000_0000);check(6,32'h8000_0000,-1,0);
    check(4,-7,0,-1);check(7,-7,0,-7);
    $display("PASS tb_divider");$finish;
  end
endmodule
