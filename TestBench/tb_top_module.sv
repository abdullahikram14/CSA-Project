`timescale 1ns / 1ps

module tb_top_module;

    logic clk;
    logic rst;

    top_module dut (
        .clk (clk),
        .rst (rst)
    );

    // 10ns clock period
    always #5 clk = ~clk;

    initial
    begin
        clk = 0;
        rst = 1;
        #20;
        rst = 0;

        #250;       // Run for 25 clock cycles
        $finish;
    end

endmodule