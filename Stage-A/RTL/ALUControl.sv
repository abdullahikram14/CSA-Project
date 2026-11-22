module ALUControl #(parameter aluoplen=2, f3len=3, f7len=7, ALUControlLen=4)(
    input logic [aluoplen-1:0] aluop, input logic [f3len-1:0] f3,
    input logic [f7len-1:0] f7, output logic [ALUControlLen-1:0] ALUctrlInput,
    output logic illegal
);
    logic register_op;
    assign register_op = aluop==2;
    always_comb begin
        illegal=0;
        ALUctrlInput=2; // add effective addresses
        case(aluop)
            1: ALUctrlInput=6;
            2,3: begin
                case(f3)
                    0: ALUctrlInput=(register_op && f7==7'h20) ? 6:2;
                    1: ALUctrlInput=4;
                    2: ALUctrlInput=8;
                    3: ALUctrlInput=9;
                    4: ALUctrlInput=3;
                    5: ALUctrlInput=(f7==7'h20) ? 7:5;
                    6: ALUctrlInput=1;
                    7: ALUctrlInput=0;
                endcase
                if(register_op || f3==1 || f3==5)
                    illegal = f7!=0 && !(f7==7'h20 && (f3==5 || (register_op && f3==0)));
            end
            default: ;
        endcase
    end
endmodule
