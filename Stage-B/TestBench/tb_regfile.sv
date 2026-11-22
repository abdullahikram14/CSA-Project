module tb_regfile;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst,we; logic [4:0] a,b,d; logic [31:0] v,x,y;
    always #5 clk=~clk;
    RegesterFIle dut(clk,rst,a,b,we,d,v,x,y);
    initial begin
        rst=1;we=1;a=0;b=31;d=0;v='1; @(negedge clk); rst=0;
        @(negedge clk); if(x!==0 || y!==0) $fatal;
        d=31; @(negedge clk); if(x!==0 || y!=='1) $fatal;
        we=0;v=0; @(negedge clk); if(y!=='1) $fatal;
        rst=1; @(negedge clk); if(y!==0) $fatal;
        $display("PASS tb_regfile"); $finish;
    end
endmodule
