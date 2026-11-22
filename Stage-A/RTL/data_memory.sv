`timescale 1ns / 1ps

module data_memory#(
    parameter int n = 32,
    parameter int depth = 32,
    parameter int f3len = 3
    )(
    input logic clk, rst,
    input logic MemRead,
    input logic MemWrite,
    input logic [f3len-1:0] f3,
    input logic [n-1:0] addr,
    input logic [n-1:0] dataW,
    output logic [n-1:0] dataR
    );
    
    logic [n-1:0] data_mem [0:depth-1];
    
    initial
    begin
        $readmemb("datamem.mem", data_mem);
    end
    
    always_comb
    begin
        dataR = 0;
        if (MemRead == 1)
        begin
            case(f3)
            3'b000: // lb
            begin
                dataR = {{24{data_mem[addr][7]}}, data_mem[addr][7:0]};
            end
            3'b001: // lh
            begin
                dataR = {{16{data_mem[addr][15]}}, data_mem[addr][15:0]};
            end
            3'b010: // lw
            begin
                dataR = data_mem[addr];
            end
            3'b100: // lbu
            begin
                dataR = {24'b0, data_mem[addr][7:0]};
            end
            3'b101: // lhu
            begin
                dataR = {16'b0, data_mem[addr][15:0]};
            end
            endcase
        end
    end
    
    always_ff@(posedge clk)
    begin
        if (rst == 1)
        begin
            for (int i = 0; i<depth; i++)
            begin
                data_mem[i] <= 0;
            end
        end
        else
        begin
            if (MemWrite == 1)
            begin
                case(f3)
                3'b000: // sb
                begin
                    data_mem[addr][7:0] <= dataW[7:0];
                end
                3'b001: // sh
                begin
                    data_mem[addr][15:0] <= dataW[15:0];
                end
                3'b010: // sw
                begin
                    data_mem[addr] <= dataW;
                end
                endcase
            end
        end
    end
    
endmodule