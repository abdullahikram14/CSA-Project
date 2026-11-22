module top_module #(parameter IMEM_FILE="InstrMemFile.mem", parameter int IMEM_BYTES=1024,
                    parameter int DMEM_WORDS=32)(
    input logic clk,rst, output logic trap, output logic [31:0] trap_cause
);
    logic [31:0] pc_wire,pc_next_wire,raw_instruction,instruction;
    logic fetch_fault,decode_fault,alu_fault,mem_fault,compressed_fault;
    logic [31:0] sequential_pc,target_pc,imm,rs_data,rt_data,alu_result,load_result,writeback;
    logic [1:0] aluop; logic [3:0] alu_control;
    logic branch,mem_read,mem_to_reg,mem_write,alu_src,reg_write;
    logic jump,jump_reg,upper,add_pc,environment,branch_taken;
    wire [2:0] funct3=instruction[14:12];
    wire [4:0] rd=instruction[11:7];
    logic [31:0] expanded;
    logic expansion_illegal;
    wire is_compressed=raw_instruction[1:0]!=2'b11;
    compressed_decoder u_expand(raw_instruction[15:0],expanded,expansion_illegal);
    assign instruction=is_compressed ? expanded : raw_instruction;
    assign compressed_fault=is_compressed && expansion_illegal;
    assign sequential_pc=pc_wire+(is_compressed ? 2 : 4);
    Instruction_memory #(.IMEM_FILE(IMEM_FILE),.depth(IMEM_BYTES))
        u_imem(.pc(pc_wire),.instruction(raw_instruction),.fetch_fault(fetch_fault));
    PC u_pc(clk,rst,pc_next_wire,pc_wire);
    ControlUnit u_crtlunit(instruction[6:0],funct3,instruction[31:25],aluop,branch,mem_read,
        mem_to_reg,mem_write,alu_src,reg_write,jump,jump_reg,upper,add_pc,decode_fault,environment);
    ALUControl u_aluctrl(aluop,funct3,instruction[31:25],alu_control,alu_fault);
    imm_generator u_immgen(instruction,imm);
    ALU u_alu(funct3,alu_control,rs_data,alu_src ? imm : rt_data,alu_result,branch_taken);
    wire redirect=jump || jump_reg || (branch && branch_taken);
    assign target_pc=jump_reg ? ((rs_data+imm) & 32'hffff_fffe) : pc_wire+imm;
    wire address_fault=redirect && target_pc[0];
    wire illegal=decode_fault || alu_fault || compressed_fault ||
                 (environment && instruction!=32'h00000073 && instruction!=32'h00100073);
    wire execute=!rst && !trap && !fetch_fault && !illegal && !address_fault && !environment;
    data_memory #(.depth(DMEM_WORDS)) u_datamem(clk,rst,execute && mem_read,execute && mem_write,
        funct3,alu_result,rt_data,load_result,mem_fault);
    assign writeback=(jump || jump_reg) ? sequential_pc : upper ? ((add_pc ? pc_wire : 0)+imm) :
                     mem_to_reg ? load_result : alu_result;
    RegesterFIle u_regfile(clk,rst,instruction[19:15],instruction[24:20],
        execute && !mem_fault && reg_write,rd,writeback,rs_data,rt_data);
    wire exception=fetch_fault || illegal || environment || address_fault || mem_fault;
    wire misaligned_data=(funct3[1:0]==1 && alu_result[0]) || (funct3==2 && alu_result[1:0]!=0);
    assign pc_next_wire=(exception || trap) ? pc_wire : redirect ? target_pc : sequential_pc;
    // Bare machine trap interface: hold faulting PC and cause until synchronous reset.
    always_ff @(posedge clk) begin
        if(rst) begin trap<=0; trap_cause<=0; end
        else if(!trap && exception) begin
            trap<=1;
            if(fetch_fault) trap_cause<=1;
            else if(illegal) trap_cause<=2;
            else if(environment) trap_cause<=instruction[20] ? 3 : 11;
            else if(address_fault) trap_cause<=0;
            else if(mem_write) trap_cause<=misaligned_data ? 6 : 7;
            else trap_cause<=misaligned_data ? 4 : 5;
        end
    end
endmodule
