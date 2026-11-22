// CUSTOM-0, funct7=0. funct3 0: XDOTP4; 1: XMAC4; 2: XACCCLR; 3: XACCREAD.
module ai_decoder(input wire [31:0] insn, output wire legal,
                  output wire [1:0] op, output wire writes_acc);
    assign op = insn[13:12];
    assign legal = insn[6:0]==7'h0b && insn[31:25]==0 && !insn[14] &&
                   (!op[1] || insn[24:15]==0);
    assign writes_acc = legal && (op==1 || op==2);
endmodule
