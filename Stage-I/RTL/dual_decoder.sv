module decode_sources(input wire [31:0] insn,output wire [4:0] ra,rb,rd,
    output wire uses_a,uses_b,writes,simple,serial);
    wire [6:0] op=insn[6:0];
    assign ra=insn[19:15];assign rb=insn[24:20];assign rd=insn[11:7];
    wire alu=(op==7'h13)||(op==7'h33 && insn[31:25]!=1);
    assign simple=alu || op==7'h37 || op==7'h17;
    wire base_op=simple || op==7'h03 || op==7'h23 || op==7'h63 || op==7'h67 || op==7'h6f;
    assign serial=!base_op; // Includes M, F, CSR, fences, environment and custom operations.
    assign uses_a=!(op==7'h37||op==7'h17||op==7'h6f||op==7'h0f);
    assign uses_b=op==7'h33||op==7'h23||op==7'h63||serial;
    assign writes=simple||op==7'h03||op==7'h67||op==7'h6f||serial;
endmodule
module dual_decoder(input wire [31:0] insn0,insn1,output wire [9:0] ra,rb,rd,
    output wire [1:0] uses_a,uses_b,writes,simple,serial);
    decode_sources a(insn0,ra[4:0],rb[4:0],rd[4:0],uses_a[0],uses_b[0],writes[0],simple[0],serial[0]);
    decode_sources b(insn1,ra[9:5],rb[9:5],rd[9:5],uses_a[1],uses_b[1],writes[1],simple[1],serial[1]);
endmodule
