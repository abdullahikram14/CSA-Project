`timescale 1ns / 1ps

module tb_top_module;

    // Testbench signals
    logic clk;
    logic rst;

    // Instantiate the Top Module
    top_module uut (
        .clk(clk),
        .rst(rst)
    );

    // Clock Generation: 10ns period (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Stimulus and Simulation Runtime
    initial begin
        // Apply reset
        rst = 1;
        #10;
        
        // Release reset and start execution
        rst = 0;
        
        // Run simulation for 200 ns
        #200;
        
        // Stop simulation
        $finish;
    end

endmodule