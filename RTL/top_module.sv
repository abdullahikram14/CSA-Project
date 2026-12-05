`timescale 1ns / 1ps


module top_module (
    input logic clk,
    input logic rst
);
    // 1. PIPELINED REGISTER SIGNAL DECLARATIONS
   
    // IF Stage Signals 
    logic [31:0] IF_pc;
    logic [31:0] IF_pc_next;
    logic [31:0] IF_pc_plus_4;
    logic [31:0] IF_instr;

    // ID Stage Signals 
    logic [31:0] ID_pc;
    logic [31:0] ID_instr;
    logic [6:0]  ID_opcode;
    logic [2:0]  ID_f3;
    logic [6:0]  ID_f7;
    logic [11:0] ID_imm_raw;
    logic [4:0]  ID_rs1_addr;
    logic [4:0]  ID_rs2_addr;
    logic [4:0]  ID_rd_addr;
    logic [31:0] ID_imm_ext;
    logic [31:0] ID_rd1;
    logic [31:0] ID_rd2;

    logic [1:0]  ID_aluOp;
    logic        ID_Branch;
    logic        ID_MemRead;
    logic        ID_MemtoReg;
    logic        ID_MemWrite;
    logic        ID_ALUSrc;
    logic        ID_RegWrite;
    //hazard detection unit control signals 
    logic       ID_PC_write;
    logic       ID_IF_ID_write;
    logic       ID_stallSel;
    // control unit mux singals leaving 
    logic [1:0]  ID_aluOp_mux;
    logic        ID_Branch_mux;
    logic        ID_MemRead_mux;
    logic        ID_MemtoReg_mux;
    logic        ID_MemWrite_mux;
    logic        ID_ALUSrc_mux;
    logic        ID_RegWrite_mux;

    // EX Stage Signals 
    logic [31:0] EX_pc;
    logic [31:0] EX_rd1;
    logic [31:0] EX_rd2;
    logic [31:0] EX_imm_ext;
    logic [4:0]  EX_rd_addr;
    // Signals added for forwarding unit
    logic [4:0]  EX_rs1_addr;
    logic [4:0]  EX_rs2_addr;

    logic [2:0]  EX_f3;
    logic [6:0]  EX_f7;

    logic [1:0]  EX_aluOp;
    logic        EX_Branch;
    logic        EX_MemRead;
    logic        EX_MemtoReg;
    logic        EX_MemWrite;
    logic        EX_ALUSrc;
    logic        EX_RegWrite;

    logic [3:0]  EX_ALUctrlInput;
    logic [31:0] EX_alu_in2;
    logic [31:0] EX_alu_result;
    logic        EX_branchCond;
    logic [31:0] EX_branch_target;

    // Forward muxes signals 
    logic [1:0]  EX_forwardA;
    logic [1:0]  EX_forwardB;
    logic [31:0] EX_forwardA_out;
    logic [31:0] EX_forwardB_out;

    // MEM Stage Signals 
    logic [31:0] MEM_branch_target;
    logic [31:0] MEM_alu_result;
    logic        MEM_branchCond;
    logic [31:0] MEM_rd2;
    logic [4:0]  MEM_rd_addr;
    logic [2:0]  MEM_f3;

    logic        MEM_RegWrite;
    logic        MEM_MemRead;
    logic        MEM_MemWrite;
    logic        MEM_MemtoReg;
    logic        MEM_Branch;

    logic        MEM_PCSrc;
    logic [31:0] MEM_dataR;

    // WB Stage Signals 
    logic [31:0] WB_mem_rd;
    logic [31:0] WB_alu_result;
    logic [4:0]  WB_rd_addr;
    logic        WB_RegWrite;
    logic        WB_MemtoReg;
    logic [31:0] WB_write_data;


   
    // 2. INSTRUCTION FETCH (IF) STAGE

    assign IF_pc_plus_4 = IF_pc + 32'd4;

    mux2 #(
        .WIDTH(32)
    ) u_pc_mux (
        .sel (MEM_PCSrc),
        .in0 (IF_pc_plus_4),
        .in1 (MEM_branch_target),
        .out (IF_pc_next)
    );

    PC #(
        .pclen(32)
    ) u_pc (
        .clk     (clk),
        .rst     (rst),
        .pc_next (IF_pc_next),
        .pc      (IF_pc),
        .PC_write (ID_PC_write)
    );

    Instruction_memory u_imem (
        .pc    (IF_pc),
        .instr (IF_instr)
    );


    // 3. IF / ID PIPELINE REGISTER

    IF_ID_Register u_if_id (
        .clk                (clk),
        .rst                (rst),
        .IF_PC_plus_4_in    (IF_pc),       // Carries instruction's own PC for branch target math
        .IF_Instruction_in  (IF_instr),
        .ID_PC_plus_4_out   (ID_pc),
        .ID_Instruction_out (ID_instr),
        .IF_ID_write (ID_IF_ID_write)
    );


    // 4. INSTRUCTION DECODE (ID) STAGE
    
    always_comb
    begin
        ID_opcode   = ID_instr[6:0];
        ID_f3       = ID_instr[14:12];
        ID_f7       = ID_instr[31:25];
        ID_rs1_addr = 5'd0;
        ID_rs2_addr = 5'd0;
        ID_rd_addr  = 5'd0;
        ID_imm_raw  = 12'd0;

        case (ID_opcode)
            7'b0110011: // R-type
            begin
                ID_rs1_addr = ID_instr[19:15];
                ID_rs2_addr = ID_instr[24:20];
                ID_rd_addr  = ID_instr[11:7];
            end
            7'b0010011, // I-type ALU
            7'b0000011: // Loads
            begin
                ID_imm_raw  = ID_instr[31:20];
                ID_rs1_addr = ID_instr[19:15];
                ID_rd_addr  = ID_instr[11:7];
            end
            7'b0100011: // S-type Stores
            begin
                ID_imm_raw  = {ID_instr[31:25], ID_instr[11:7]};
                ID_rs1_addr = ID_instr[19:15];
                ID_rs2_addr = ID_instr[24:20];
            end
            7'b1100011: // B-type Branches
            begin
                ID_imm_raw  = {ID_instr[31], ID_instr[7], ID_instr[30:25], ID_instr[11:8]};
                ID_rs1_addr = ID_instr[19:15];
                ID_rs2_addr = ID_instr[24:20];
            end
            default:
            begin
                // Retains default zeroes
            end
        endcase
    end

    ControlUnit #(
        .oplen(7),
        .aluopLen(2)
    ) u_ctrlunit (
        .opcode   (ID_opcode),
        .aluop    (ID_aluOp),
        .Branch   (ID_Branch),
        .MemRead  (ID_MemRead),
        .MemtoReg (ID_MemtoReg),
        .MemWrite (ID_MemWrite),
        .ALUSrc   (ID_ALUSrc),
        .RegWrite (ID_RegWrite)
    );

    ControlUnitMux #(
        .aluopLen(2)
    ) u_ctrl_mux (
        .stallSel    (ID_stallSel),
        .aluop_in    (ID_aluOp),
        .Branch_in   (ID_Branch),
        .MemRead_in  (ID_MemRead),
        .MemtoReg_in (ID_MemtoReg),
        .MemWrite_in (ID_MemWrite),
        .ALUSrc_in   (ID_ALUSrc),
        .RegWrite_in (ID_RegWrite),
        .aluop_out   (ID_aluOp_mux),
        .Branch_out  (ID_Branch_mux),
        .MemRead_out (ID_MemRead_mux),
        .MemtoReg_out(ID_MemtoReg_mux),
        .MemWrite_out(ID_MemWrite_mux),
        .ALUSrc_out  (ID_ALUSrc_mux),
        .RegWrite_out(ID_RegWrite_mux)
    );

    RegesterFIle #(
        .address(5),
        .n(32),
        .depth(32)
    ) u_regfile (
        .clk          (clk),
        .rst          (rst),
        .ra1          (ID_rs1_addr),
        .ra2          (ID_rs2_addr),
        .write_enable (WB_RegWrite),
        .wa           (WB_rd_addr),
        .wr           (WB_write_data),
        .rd1          (ID_rd1),
        .rd2          (ID_rd2)
    );

    imm_generator #(
        .immlen(12),
        .n(32)
    ) u_immgen (
        .imm (ID_imm_raw),
        .ri  (ID_imm_ext)
    );


    // 5. ID / EX PIPELINE REGISTER
    
    ID_EX_Register #(
        .PC(32),
        .N(32),
        .F7(7),
        .F3(3),
        .IMM(32),
        .ADDRESS(5)
    ) u_id_ex (
        .clk              (clk),
        .rst              (rst),
        .ID_PC_in         (ID_pc),
        .ID_rd1_in        (ID_rd1),
        .ID_rd2_in        (ID_rd2),
        .ID_immediate_in  (ID_imm_ext),
        .ID_f3_in         (ID_f3),
        .ID_f7_in         (ID_f7),
        .ID_rd_in         (ID_rd_addr),
        // forwarding changes here 
        .ID_rs1_in        (ID_rs1_addr),
        .ID_rs2_in        (ID_rs2_addr),
        .ID_regWrite      (ID_RegWrite_mux),
        .ID_aluSrc        (ID_ALUSrc_mux),
        .ID_memRead       (ID_MemRead_mux),
        .ID_memWrite      (ID_MemWrite_mux),
        .ID_memToReg      (ID_MemtoReg_mux),
        .ID_branch        (ID_Branch_mux),
        .ID_aluOp         (ID_aluOp_mux),
        .EX_PC_out        (EX_pc),
        .EX_rd1_out       (EX_rd1),
        .EX_rd2_out       (EX_rd2),
        .EX_rs1_out       (EX_rs1_addr),
        .EX_rs2_out       (EX_rs2_addr),
        .EX_immediate_out (EX_imm_ext),
        .EX_rd_out        (EX_rd_addr),
        .EX_f3_out        (EX_f3),
        .EX_f7_out        (EX_f7),
        .EX_regWrite      (EX_RegWrite),
        .EX_aluSrc        (EX_ALUSrc),
        .EX_memRead       (EX_MemRead),
        .EX_memWrite      (EX_MemWrite),
        .EX_memToReg      (EX_MemtoReg),
        .EX_branch        (EX_Branch),
        .EX_aluOp         (EX_aluOp)
    );


    
    // 6. EXECUTE (EX) STAGE
    
    assign EX_branch_target = EX_pc + (EX_imm_ext << 1);
    
    // forwarding muxes 
    // forward A mux
    mux3 #(
        .WIDTH(32)
    ) u_forwardA (
        .sel(EX_forwardA),
        .in0(EX_rd1),
        .in1(WB_write_data),
        .in2(MEM_alu_result),
        .out(EX_forwardA_out)
    );
    // forward B mux
    mux3 #(
        .WIDTH(32)
    ) u_forwardB (
        .sel(EX_forwardB),
        .in0(EX_rd2),
        .in1(WB_write_data),
        .in2(MEM_alu_result),
        .out(EX_forwardB_out)
    );

    // Alu src mux
    mux2 #(
        .WIDTH(32)
    ) u_alusrc_mux (
        .sel (EX_ALUSrc),
        .in0 (EX_forwardB_out),
        .in1 (EX_imm_ext),
        .out (EX_alu_in2)
    );

    ALUControl #(
        .aluoplen(2),
        .f3len(3),
        .f7len(7),
        .ALUControlLen(4)
    ) u_aluctrl (
        .aluop        (EX_aluOp),
        .f3           (EX_f3),
        .f7           (EX_f7),
        .ALUctrlInput (EX_ALUctrlInput)
    );

    ALU #(
        .ALUControlLen(4),
        .n(32),
        .f3len(3)
    ) u_alu (
        .f3           (EX_f3),
        .ALUctrlInput (EX_ALUctrlInput),
        .rs           (EX_forwardA_out),
        .rt           (EX_alu_in2),
        .rd           (EX_alu_result),
        .branchCond   (EX_branchCond)
    );


    
    // 7. EX / MEM PIPELINE REGISTER
    
    EX_MEM_Register #(
        .N(32),
        .PC(32),
        .ADDRESS(5),
        .F3(3)
    ) u_ex_mem (
        .clk                (clk),
        .rst                (rst),
        .EX_pc_in           (EX_branch_target),
        .EX_alu_result_in   (EX_alu_result),
        .EX_zero_in         (EX_branchCond),
        .EX_rd2_in          (EX_forwardB_out),
        .EX_rd_in           (EX_rd_addr),
        .EX_f3_in           (EX_f3),
        .EX_regWrite        (EX_RegWrite),
        .EX_memRead         (EX_MemRead),
        .EX_memWrite        (EX_MemWrite),
        .EX_memToReg        (EX_MemtoReg),
        .EX_branch          (EX_Branch),
        .MEM_pc_out         (MEM_branch_target),
        .MEM_alu_result_out (MEM_alu_result),
        .MEM_zero_out       (MEM_branchCond),
        .MEM_rd2_out        (MEM_rd2),
        .MEM_rd_out         (MEM_rd_addr),
        .MEM_f3_out         (MEM_f3),
        .MEM_regWrite       (MEM_RegWrite),
        .MEM_memRead        (MEM_MemRead),
        .MEM_memWrite       (MEM_MemWrite),
        .MEM_memToReg       (MEM_MemtoReg),
        .MEM_branch         (MEM_Branch)
    );


    
    // 8. MEMORY ACCESS (MEM) STAGE
    
    assign MEM_PCSrc = MEM_Branch & MEM_branchCond;

    data_memory #(
        .n(32),
        .depth(32),
        .f3len(3)
    ) u_datamem (
        .clk      (clk),
        .rst      (rst),
        .MemRead  (MEM_MemRead),
        .MemWrite (MEM_MemWrite),
        .f3       (MEM_f3),
        .addr     (MEM_alu_result),
        .dataW    (MEM_rd2),
        .dataR    (MEM_dataR)
    );


    
    // 9. MEM / WB PIPELINE REGISTER
    
    MEM_WB_Register #(
        .N(32),
        .ADDRESS(5)
    ) u_mem_wb (
        .rst           (rst),
        .clk           (clk),
        .MEM_mem_rd_in (MEM_dataR),
        .MEM_alu_r_in  (MEM_alu_result),
        .MEM_rd_in     (MEM_rd_addr),
        .WB_mem_rd_out (WB_mem_rd),
        .WB_alu_r_out  (WB_alu_result),
        .WB_rd_out     (WB_rd_addr),
        .MEM_regWrite  (MEM_RegWrite),
        .MEM_memToReg  (MEM_MemtoReg),
        .WB_regWrite   (WB_RegWrite),
        .WB_memToReg   (WB_MemtoReg)
    );


    
    // 10. WRITE-BACK (WB) STAGE
    
    mux2 #(
        .WIDTH(32)
    ) u_memtoreg_mux (
        .sel (WB_MemtoReg),
        .in0 (WB_alu_result),
        .in1 (WB_mem_rd),
        .out (WB_write_data)
    );

    
    // 11. HAZARD DETECTION AND FORWARDING UNIT

    Forwarding_Unit #(
        .ADDRESS(5)
     ) forwarding_Unit (
        .EX_ra1      (EX_rs1_addr),
        .EX_ra2      (EX_rs2_addr),
        .MEM_rd      (MEM_rd_addr),
        .WB_rd       (WB_rd_addr),
        .MEM_regWrite(MEM_RegWrite),
        .WB_regWrite (WB_RegWrite),
        .forwardA    (EX_forwardA),
        .forwardB    (EX_forwardB)
    );

    Hazard_Detection_Unit #(
        .ADDRESS(5)
     ) hazard_Detection_Unit (
        .EX_rd_out     (EX_rd_addr),
        .ID_rs1_out    (ID_rs1_addr),
        .ID_rs2_out    (ID_rs2_addr),
        .EX_memRead_out(EX_MemRead),
        .IF_ID_writeOut(ID_IF_ID_write),
        .PC_write      (ID_PC_write),
        .stallSel      (ID_stallSel)
    );
endmodule

