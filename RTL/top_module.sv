`timescale 1ns / 1ps

module top_module (
    input logic clk,
    input logic rst
    );
    
    logic [1:0] aluop_wire; 
    logic Branch;
    logic MemRead;
    logic MemtoReg;
    logic MemWrite;
    logic ALUSrc;
    logic RegWrite;
    logic [3:0] ALUctrlInput_wire;

    logic [31:0] pc_wire;
    logic [31:0] pc_next_wire;
    logic [31:0] pc_plus_4_wire;
    logic [31:0] pc_branch_target_wire;
    logic branchCond_wire;
    logic PCSrc_wire;
    
    
    logic [31:0] instr;
    logic [6:0]  opcode_wire; 
    logic [2:0]  f3_wire;
    logic [6:0]  f7_wire;
    logic [11:0] imm_wire;
    logic [4:0]  rs_addr_wire;
    logic [4:0]  rt_addr_wire;
    logic [4:0]  rd_addr_wire;
    
    logic [31:0] imm_out_wire;
    logic [31:0] rs_data_wire;      
    logic [31:0] rt_data_wire;     

    logic [31:0] alu_result_wire;
    logic [31:0] alu_in2_wire; // Imm or rt multiplexer
    logic [31:0] dataR_wire;
    logic [31:0] wb_data_wire; // write back wire


    assign pc_plus_4_wire = pc_wire + 32'd4;
    assign pc_branch_target_wire = pc_wire + (imm_out_wire << 1);
    assign PCSrc_wire = Branch & branchCond_wire;


    //Decoder
    always_comb
    begin
        
        opcode_wire = instr[6:0];
        
        rs_addr_wire = 0;
        rt_addr_wire = 0;
        rd_addr_wire = 0;
        f3_wire = 0;
        f7_wire = 0;
        imm_wire = 0;
        
        if (opcode_wire == 51)
        begin
        rs_addr_wire = instr[19:15];
        rt_addr_wire = instr[24:20];
        rd_addr_wire = instr[11:7];
        f7_wire = instr[31:25];
        f3_wire = instr[14:12];
        end
        if (opcode_wire == 19)
        begin
        imm_wire = instr[31:20];
        rs_addr_wire = instr[19:15];
        f3_wire = instr[14:12];
        rd_addr_wire = instr[11:7];
        end
        if (opcode_wire == 3)
        begin
        imm_wire = instr[31:20];
        rs_addr_wire = instr[19:15];
        f3_wire = instr[14:12];
        rd_addr_wire = instr[11:7];
        end
        if (opcode_wire == 35)
        begin
        imm_wire = {instr[31:25], instr[11:7]};
        rs_addr_wire = instr[19:15];
        rt_addr_wire = instr[24:20];
        f3_wire = instr[14:12];
        end
        if (opcode_wire == 99)
        begin
        imm_wire = {instr[31], instr[7], instr[30:25], instr[11:8]};
        rs_addr_wire = instr[19:15];
        rt_addr_wire = instr[24:20];
        f3_wire = instr[14:12];
        end
    end
           

    
    always_comb
        begin
            if (PCSrc_wire == 1'b1)
            begin
                pc_next_wire = pc_branch_target_wire;
            end
            else
            begin
                pc_next_wire = pc_plus_4_wire;
            end
        end

    IF_ID_Register uut (
        .clk               (clk),
        .rst               (rst),
        .IF_PC_plus_4_in   (IF_PC_plus_4_in),
        .IF_Instruction_in (IF_Instruction_in),
        .ID_PC_plus_4_out  (ID_PC_plus_4_out),
        .ID_Instruction_out(ID_Instruction_out)
    );    
    // PC
    PC#(
        .pclen(32)
        ) u_pc (
            .clk (clk),
            .rst (rst),
            .pc_next (pc_next_wire),
            .pc (pc_wire)
        );

    // Control Unit
    ControlUnit#(
        .oplen(7),
        .aluopLen(2)
    ) u_crtlunit (
        .opcode (opcode_wire),
        .aluop (aluop_wire),
        .Branch (Branch),
        .MemRead (MemRead),
        .MemtoReg (MemtoReg),
        .MemWrite (MemWrite),
        .ALUSrc (ALUSrc),
        .RegWrite (RegWrite)
    );
    
    // ALU Control
    ALUControl#(
        .aluoplen(2),
        .f3len(3),
        .f7len(7),
        .ALUControlLen(4)
    ) u_aluctrl (
        .aluop(aluop_wire),
        .f3(f3_wire),
        .f7(f7_wire),
        .ALUctrlInput (ALUctrlInput_wire)
    );
    
    // Instruction Memory
    Instruction_memory u_imem (
        .pc(pc_wire),
        .instr(instr)
    );

    // Register File
    RegesterFIle#(
        .address(5),
        .n(32),
        .depth(32)
    ) u_regfile (
        .clk (clk),
        .rst (rst),
        .ra1 (rs_addr_wire),
        .ra2 (rt_addr_wire),
        .write_enable (RegWrite),
        .wa (rd_addr_wire),
        .wr (wb_data_wire),
        .rd1 (rs_data_wire),
        .rd2 (rt_data_wire)
    );
    
    // Immediate Generator
    imm_generator#(
        .immlen(12),
        .n(32)
    )u_immgen(
        .imm(imm_wire),
        .ri(imm_out_wire)
    );
    
    // ALUSrc Multiplexer
    always_comb
    begin
        if (ALUSrc == 1)
        begin
            alu_in2_wire = imm_out_wire;
        end
        else
        begin
            alu_in2_wire = rt_data_wire;
        end
    end

    // ALU
    ALU#(
        .ALUControlLen(4),
        .n(32),
        .f3len(3)
    ) u_alu (
        .f3(f3_wire),
        .ALUctrlInput(ALUctrlInput_wire),
        .rs (rs_data_wire),
        .rt (alu_in2_wire),
        .rd (alu_result_wire),
        .branchCond(branchCond_wire)
    );

    // Data Memory
    data_memory#(
        .n(32),
        .depth(32),
        .f3len(3)
    ) u_datamem (
        .clk (clk),
        .rst (rst),
        .MemRead (MemRead),
        .MemWrite (MemWrite),
        .f3 (f3_wire),
        .addr (alu_result_wire),
        .dataW (rt_data_wire),
        .dataR (dataR_wire)
    );

    // MemtoReg Multiplexer
    always_comb
    begin
        if (MemtoReg == 1)
        begin
            wb_data_wire = dataR_wire;
        end
        else
        begin
            wb_data_wire = alu_result_wire;
        end
    end

endmodule