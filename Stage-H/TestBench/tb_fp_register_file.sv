`timescale 1ns/1ps
module tb_fp_register_file;
    reg clk=0, we=0; always #5 clk=~clk;
    reg [4:0] wa=0,a=0,b=0,c=0;reg [31:0] w=0;
    wire [31:0] x,y,z;
    fp_register_file dut(clk,we,wa,w,a,b,c,x,y,z);
    integer i;
    initial begin
        for(i=0;i<32;i=i+1)begin @(negedge clk);we=1;wa=i;w=32'hff00+i;end
        @(negedge clk);we=0;
        for(i=0;i<32;i=i+1)begin
            a=i;b=31-i;c=(i+9)%32;#1;
            if(x!==32'hff00+i || y!==32'hff00+b || z!==32'hff00+c)$fatal(1,"FP read port at %d",i);
        end
        $display("PASS tb_fp_register_file"); $finish;
    end
endmodule
