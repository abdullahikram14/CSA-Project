`timescale 1ns / 1ps

module RegesterFIle#(
    parameter int address = 5,
    parameter int n = 32,
    parameter int depth = 32
    )(
    input logic clk, rst,
    input logic [address-1:0] ra1,
    input logic [address-1:0] ra2,
    
    input logic write_enable,
    input logic [address-1:0] wa,
    input logic [n-1:0] wr,
    output logic [n-1:0] rd1,
    output logic [n-1:0] rd2
    
    
    );
    logic [n-1:0] reg_mem [0:depth-1];
    
    // initial
    // begin
    //     $readmemb("regmem.mem", reg_mem);
    // end
    
    assign rd1 = reg_mem[ra1];
    assign rd2 = reg_mem[ra2]; 
    
    always_ff@(posedge clk)
    begin
        if (rst == 1)
        begin
            for (int i = 0; i<depth; i++)
            begin
                reg_mem[i] <= 0;
            end
        end
        else
        begin
            if (write_enable == 1)
            begin
                reg_mem[wa] <= wr;
            end
        end
    end
    
    
endmodule
