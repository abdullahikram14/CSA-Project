module tb_regfile;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst,we; logic [4:0] a,b,d; logic [31:0] v,x,y;
    always #5 clk=~clk;
    RegesterFIle dut(.clk(clk), .rst(rst), .ra1(a), .ra2(b),
        .write_enable(we), .wa(d), .wr(v), .rd1(x), .rd2(y),
        .ra3(5'd0), .ra4(5'd0), .write_enable1(1'b0), .wa1(5'd0), .wr1(32'd0));
    initial begin
        rst=1;we=1;a=0;b=31;d=0;v='1; @(negedge clk); rst=0;
        @(negedge clk); if(x!==0 || y!==0) $fatal;
        d=31; @(negedge clk); if(x!==0 || y!=='1) $fatal;
        we=0;v=0; @(negedge clk); if(y!=='1) $fatal;
        rst=1; @(negedge clk); if(y!==0) $fatal;
        $display("PASS tb_regfile"); $finish;
    end
endmodule
