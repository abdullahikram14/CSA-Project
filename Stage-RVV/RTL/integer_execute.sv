module integer_execute(input wire [31:0] insn,pc,a,b,input wire [2:0] bytes,
    output wire [31:0] value,addr,next_pc,output wire writes,load,store,taken,illegal,env);
    wire [1:0] op;wire branch,from_mem,imm_src,jump,jreg,upper,add_pc,bad_ctrl,bad_alu,cond;
    wire [31:0] imm,sum;wire [3:0] fncode;
    ControlUnit controls(.opcode(insn[6:0]),.f3(insn[14:12]),.f7(insn[31:25]),.aluop(op),
        .Branch(branch),.MemRead(load),.MemtoReg(from_mem),.MemWrite(store),.ALUSrc(imm_src),
        .RegWrite(writes),.Jump(jump),.JumpReg(jreg),.Upper(upper),.AddPC(add_pc),
        .illegal(bad_ctrl),.environment(env));
    ALUControl choose(.aluop(op),.f3(insn[14:12]),.f7(insn[31:25]),.ALUctrlInput(fncode),.illegal(bad_alu));
    imm_generator immediate(insn,imm);
    ALU arithmetic(.f3(insn[14:12]),.ALUctrlInput(fncode),.rs(a),.rt(imm_src?imm:b),.rd(sum),.branchCond(cond));
    assign addr=a+imm;
    assign value=(jump||jreg)?pc+bytes:upper?(add_pc?pc+imm:imm):sum;
    assign taken=jump||jreg||(branch&&cond);
    assign next_pc=jreg?(addr&32'hfffffffe):pc+imm;
    assign illegal=bad_ctrl||bad_alu||(env && insn!=32'h73 && insn!=32'h00100073);
endmodule
