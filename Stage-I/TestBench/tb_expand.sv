module tb_expand;
    timeunit 1ns; timeprecision 1ps;
    logic [15:0] c;logic [31:0] i;logic bad;
    compressed_decoder dut(c,i,bad);
    task check(input logic [15:0] halfword,input logic [31:0] expected);
        c=halfword;#1;if(bad!==0 || i!==expected) $fatal(1,"%h expanded to %h expected %h",c,i,expected);
    endtask
    task reserved(input logic [15:0] halfword);
        c=halfword;#1;if(bad!==1) $fatal(1,"%h must be illegal",c);
    endtask
    initial begin
        check(16'h0001,32'h00000013);check(16'h157d,32'hfff50513); // c.addi a0,-1
        check(16'h8082,32'h00008067);check(16'h9002,32'h00100073);
        check(16'h9502,32'h000500e7);check(16'h4501,32'h00000513);
        reserved(0);reserved(16'h4002);reserved(16'h8002);reserved(16'h1002);reserved(16'h6000);
        $display("PASS tb_expand"); $finish;
    end
endmodule
