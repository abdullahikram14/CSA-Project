`timescale 1ns/1ps
module tb_multiplier;
  reg [2:0] f;
  reg [31:0] a,b;
  wire [31:0] y;
  multiplier d(f,a,b,y);
  task check(input [2:0] op, input [31:0] x,z,expected);
    begin f=op;a=x;b=z;#1;if(y!==expected)$fatal(1,"mul op=%d expected %h got %h",op,expected,y);end
  endtask
  initial begin
    check(0,-7,13,-91);check(1,-1,2,32'hffffffff);check(1,32'h80000000,32'h80000000,32'h40000000);
    check(2,32'h80000000,32'hffffffff,32'h80000000);check(3,32'hffffffff,32'hffffffff,32'hfffffffe);
    $display("PASS tb_multiplier");$finish;
  end
endmodule
