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
    initial
    begin
        $readmemb("regmem.mem", reg_mem);
        ;
    end
    // assign rd1 = reg_mem[ra1];
    // assign rd2 = reg_mem[ra2]; 
    // same stage ID/WB forwarding
    always_comb 
    begin
        if(ra1 == 5'd0)
        begin
            rd1 = 32'd0;
        end    
        else if (write_enable == 1 && wa == ra1)
        begin
            rd1 = wr;
        end
        else
        begin
            rd1 = reg_mem[ra1];
        end
        
        if(ra2 == 5'd0)
        begin
            rd2 = 32'd0;
        end
        else if(write_enable == 1 && wa == ra2)
        begin
            rd2 = wr;
        end
        else
        begin
            rd2 = reg_mem[ra2];
        end
    end
    always@(posedge clk)
    begin
        if (rst == 1)
        begin
           $readmemb("regmem.mem", reg_mem);
           // register x0 hardwired to 0
           reg_mem[0] <= 32'b0;
        end
        else
            begin
                if (write_enable == 1 && wa != 5'd0)
                begin
                    reg_mem[wa] <= wr;
                end
            end
    end
    
    
endmodule
