`timescale 1ns / 1ps

module Instruction_memory#(
    parameter int f3len = 3,
    parameter int f7len = 7,
    parameter int insROMlen = 8,
    parameter int inslen = 32,
    parameter int oplen = 7,
    parameter int depth = 76,
    parameter int pclen = 32,
    parameter int reglen = 5,
    parameter int immlen = 12
    )(
    input logic [pclen-1:0]pc,
    output logic [inslen-1:0] instr
     
    // output logic [f3len-1:0] f3,
    // output logic [f7len-1:0] f7,
    // output logic [immlen-1:0]imm,
    // output logic [reglen-1:0]rs,
    // output logic [reglen-1:0]rt,
    // output logic [reglen-1:0]rd,
    // output logic [oplen-1:0]opcode
    );
    logic [insROMlen-1:0] rom [0:depth-1];
    initial
    begin
        $readmemb("InstrMemFile.mem",rom);
    end
    
    // logic [inslen-1:0] instr;
    always_comb
    begin
        instr = {rom[pc+3], rom[pc+2], rom[pc+1], rom[pc]};
        // opcode = instr[6:0];
        
        // rs = 0;
        // rt = 0;
        // rd = 0;
        // f3 = 0;
        // f7 = 0;
        // imm = 0;
        
        // if (opcode == 51)
        // begin
        // rs = instr[19:15];
        // rt = instr[24:20];
        // rd = instr[11:7];
        // f7 = instr[31:25];
        // f3 = instr[14:12];
        // end
        // if (opcode == 19)
        // begin
        // imm = instr[31:20];
        // rs = instr[19:15];
        // f3 = instr[14:12];
        // rd = instr[11:7];
        // end
        // if (opcode == 3)
        // begin
        // imm = instr[31:20];
        // rs = instr[19:15];
        // f3 = instr[14:12];
        // rd = instr[11:7];
        // end
        // if (opcode == 35)
        // begin
        // imm = {instr[31:25], instr[11:7]};
        // rs = instr[19:15];
        // rt = instr[24:20];
        // f3 = instr[14:12];
        // end
        // if (opcode == 99)
        // begin
        // imm = {instr[31], instr[7], instr[30:25], instr[11:8]};
        // rs = instr[19:15];
        // rt = instr[24:20];
        // f3 = instr[14:12];
        // end
    end
           
endmodule