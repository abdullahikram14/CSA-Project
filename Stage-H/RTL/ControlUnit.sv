module ControlUnit #(parameter oplen=7, aluopLen=2)(
    input logic [oplen-1:0] opcode, input logic [2:0] f3,input logic [6:0] f7,
    output logic [aluopLen-1:0] aluop,
    output logic Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite,
                 Jump, JumpReg, Upper, AddPC, illegal, environment
);
    always_comb begin
        {Branch,MemRead,MemtoReg,MemWrite,ALUSrc,RegWrite,Jump,JumpReg,Upper,AddPC,illegal,environment}='0;
        aluop=0;
        case(opcode)
            7'h33: begin RegWrite=1; aluop=2; end
            7'h13: begin RegWrite=1; ALUSrc=1; aluop=3; end
            7'h03: begin
                illegal=(f3==3 || f3>5); ALUSrc=1;
                MemRead=!illegal; RegWrite=!illegal; MemtoReg=!illegal;
            end
            7'h23: begin illegal=f3>2; MemWrite=!illegal; ALUSrc=1; end
            7'h63: begin illegal=(f3==2 || f3==3); Branch=!illegal; aluop=1; end
            7'h37,7'h17: begin RegWrite=1; Upper=1; AddPC=opcode==7'h17; end
            7'h6f: begin RegWrite=1; Jump=1; end
            7'h67: begin illegal=f3!=0; RegWrite=!illegal; JumpReg=!illegal; end
            7'h0f: illegal=f3!=0; // FENCE: in-order single memory port, nothing outstanding
            7'h73: begin environment=(f3==0 && f7==0); illegal=!environment; end
            default: illegal=1;
        endcase
    end
endmodule
