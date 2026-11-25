`timescale 1ns / 1ps

module top_module (
    input logic clk,
    input logic rst
    );
    // control signals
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
    logic [31:0] ID_PC_plus_4_out;
    logic [31:0] ID_Instruction_out;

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
        .IF_PC_plus_4_in   (pc_wire),
        .IF_Instruction_in (instr),
        .ID_PC_plus_4_out  (ID_PC_plus_4_out),
        .ID_Instruction_out(ID_Instruction_out)
    );    

    ID_EX_Register ID_EX_uut (
        .clk             (clk),
        .rst             (rst),
        .ID_PC_in        (ID_PC_in),
        .ID_rd1_in       (ID_rd1_in),
        .ID_rd2_in       (ID_rd2_in),
        .ID_immediate_in (ID_immediate_in),
        .ID_f3_in        (ID_f3_in),
        .ID_f7_in        (ID_f7_in),
        .ID_rd_in        (ID_rd_in),
        .ID_regWrite     (ID_regWrite),
        .ID_aluSrc       (ID_aluSrc),
        .ID_memRead      (ID_memRead),
        .ID_memWrite     (ID_memWrite),
        .ID_memToReg     (ID_memToReg),
        .ID_branch       (ID_branch),
        .ID_aluOp        (ID_aluOp),
        .EX_PC_out       (EX_PC_out),
        .EX_rd1_out      (EX_rd1_out),
        .EX_rd2_out      (EX_rd2_out),
        .EX_immediate_out(EX_immediate_out),
        .EX_rd_out       (EX_rd_out),
        .EX_f3_out       (EX_f3_out),
        .EX_f7_out       (EX_f7_out),
        .EX_regWrite     (EX_regWrite),
        .EX_aluSrc       (EX_aluSrc),
        .EX_memRead      (EX_memRead),
        .EX_memWrite     (EX_memWrite),
        .EX_memToReg     (EX_memToReg),
        .EX_branch       (EX_branch),
        .EX_aluOp        (EX_aluOp)
    );

    EX_MEM_Register EX_MEM_Register_uut (
        .clk               (clk),
        .rst               (rst),
        .EX_pc_in          (EX_pc_in),
        .EX_alu_result_in  (EX_alu_result_in),
        .EX_zero_in        (EX_zero_in),
        .EX_rd2_in         (EX_rd2_in),
        .EX_rd_in          (EX_rd_in),
        .EX_regWrite       (EX_regWrite),
        .EX_memRead        (EX_memRead),
        .EX_memWrite       (EX_memWrite),
        .EX_memToReg       (EX_memToReg),
        .EX_branch         (EX_branch),
        .MEM_pc_out        (MEM_pc_out),
        .MEM_alu_result_out(MEM_alu_result_out),
        .MEM_zero_out      (MEM_zero_out),
        .MEM_rd2_out       (MEM_rd2_out),
        .MEM_rd_out        (MEM_rd_out),
        .MEM_regWrite      (MEM_regWrite),
        .MEM_memRead       (MEM_memRead),
        .MEM_memWrite      (MEM_memWrite),
        .MEM_memToReg      (MEM_memToReg),
        .MEM_branch        (MEM_branch)
    );

    MEM_WB_Register  meM_WB_Register_uut (
        .rst          (rst),
        .clk          (clk),
        .MEM_mem_rd_in(MEM_mem_rd_in),
        .MEM_alu_r_in (MEM_alu_r_in),
        .MEM_rd_in    (MEM_rd_in),
        .WB_mem_rd_out(WB_mem_rd_out),
        .WB_alu_r_out (WB_alu_r_out),
        .WB_rd_out    (WB_rd_out),
        .MEM_regWrite (MEM_regWrite),
        .MEM_memToReg (MEM_memToReg),
        .WB_regWrite  (WB_regWrite),
        .WB_memToReg  (WB_memToReg)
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