`timescale 1ps/1ps
module tb_IF_ID_Register;
    logic clk;
    logic rst;
    logic [31:0] IF_PC_plus_4_in;    // PC + 4 from IF stage
    logic [31:0] IF_Instruction_in;  // Instruction fetched from Instruction Memory

    
    logic [31:0] ID_PC_plus_4_out;  // Registered PC + 4
    logic [31:0] ID_Instruction_out;

    IF_ID_Register uut(
        .clk(clk),
        .rst(rst),
        .IF_PC_plus_4_in(IF_PC_plus_4_in),
        .IF_Instruction_in(IF_Instruction_in),
        .ID_PC_plus_4_out(ID_PC_plus_4_out),
        .ID_Instruction_out(ID_Instruction_out)
    );
    initial
    begin
        clk = 0;
        forever #5 clk =~clk;
    end
    initial begin
        rst = 1'b1;
        IF_PC_plus_4_in   = 32'h0000_0004;
        IF_Instruction_in = 32'h0050_0113;
        #10;
        rst = 1'b0;

        #10;
        IF_PC_plus_4_in   = 32'h0000_0008;
        IF_Instruction_in = 32'h0020_81B3;
        #10;

        // Mid-cycle reset
        rst = 1;
        #10;
        IF_PC_plus_4_in   = 32'h0000_000C;
        IF_Instruction_in = 32'h0020_81B3;
        #10;
        $finish;
    end
    
endmodule