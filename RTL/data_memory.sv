`timescale 1ns / 1ps

module data_memory#(
    parameter int n = 32,
    // currently using depth of only 32 , standard 32 bit riscv is 4GB
    parameter int depth = 32,
    parameter int f3len = 3
    )(
    input logic clk,rst,
    input logic MemRead,
    input logic MemWrite,
    input logic [f3len-1:0] f3,
    input logic [n-1:0] addr,
    input logic [n-1:0] dataW,
    output logic [n-1:0] dataR
    );

    // local paramete, 
    localparam int ADDR_WIDTH = 5;
    // Memory array
    logic [n-1:0] data_mem [0:depth-1];
    // INTERNAL WIRES 
    logic [1:0] byteOffet;                  // last two bits of 32 bit address to select which byte(1-4) in one word to access  
    logic [ADDR_WIDTH-1:0] wordAddress;     //  since depth of memory is only 32 word , we only need to use 5 bits of remaining 30 bit address
    logic [n-1:0] wordData;                 // Internal wire that holds the read data 
    
    
    assign byteOffet = addr[1:0];
    assign wordAddress = addr[6:2];
    assign wordData = data_mem[wordAddress];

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
                // last two bits of the address deicde which byte are we addressing                                                                                                                                                                                                                                                                    
                case(byteOffet)
                    2'b00:  dataR = {{24{wordData[7]}}, wordData[7:0]};
                    2'b01:  dataR = {{24{wordData[15]}}, wordData[15:8]};
                    2'b10:  dataR = {{24{wordData[23]}}, wordData[23:16]};
                    2'b11:  dataR = {{24{wordData[31]}}, wordData[31:24]};
                    default: dataR = {{24{wordData[7]}}, wordData[7:0]};
                endcase

            end
            3'b001: // lh
            begin
                // loading either the first half word or the 2nd depending on 2nd LSB of 32 bit address
                if(byteOffet[1] == 1'b0)
                begin
                    dataR = {{16{wordData[15]}}, wordData[15:0]};
                end
                else
                begin
                    dataR = {{16{wordData[31]}}, wordData[31:16]};
                end
            end
            3'b010: // lw
            begin
                dataR = wordData;
            end
            3'b100: // lbu
            begin
               case(byteOffet)
                    2'b00:  dataR ={24'd0 , wordData[7:0]};
                    2'b01:  dataR = {24'd0, wordData[15:8]};
                    2'b10:  dataR = {24'd0, wordData[23:16]};
                    2'b11:  dataR = {24'd0, wordData[31:24]};
                    default: dataR = {24'd0, wordData[7:0]};
                endcase
            end
            3'b101: // lhu
            begin
                if(byteOffet[1] == 1'b0)
                begin
                    dataR = {16'd0, wordData[15:0]};
                end
                else
                begin
                    dataR = {16'd0, wordData[31:16]};
                end
            end
            default: dataR = wordData;
            endcase
        end
    end
    
    always@(posedge clk )
    begin
        if (rst == 1)
        begin
            begin
            $readmemb("datamem.mem", data_mem);
            end
        end
        else
        begin
            begin
                if (MemWrite == 1)
                begin
                    case(f3)
                    3'b000: // sb
                    begin
                        case(byteOffet)
                        2'b00: data_mem[wordAddress][7:0] <= dataW[7:0]; 
                        2'b01: data_mem[wordAddress][15:8] <= dataW[7:0];
                        2'b10: data_mem[wordAddress][23:16] <= dataW[7:0];
                        2'b11: data_mem[wordAddress][31:24] <= dataW[7:0];
                        default:data_mem[wordAddress][7:0] <= dataW[7:0];
                        endcase
                    end
                    3'b001: // sh
                    begin
                        if(byteOffet[1] == 1'b0)
                        begin
                            data_mem[wordAddress][15:0] <= dataW[15:0];
                        end
                        else
                        begin
                            data_mem[wordAddress][31:16] <= dataW[15:0];
                        end
                    end
                    3'b010: // sw
                    begin
                        data_mem[wordAddress] <= dataW;
                    end
                    default:
                        data_mem[wordAddress] <= dataW;
                    endcase
                end
            end
        end
    end
    
endmodule