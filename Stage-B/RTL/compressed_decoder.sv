module compressed_decoder #(parameter ENABLE_F=0)(
    input logic [15:0] compressed,output logic [31:0] instruction,output logic illegal
);
    wire [15:0] c=compressed;
    wire [4:0] rd=c[11:7], rs2=c[6:2];
    wire [4:0] compact_a={2'b01,c[9:7]}, compact_b={2'b01,c[4:2]};
    wire [11:0] ci={{7{c[12]}},c[6:2]};
    wire [11:0] word_off={5'b0,c[5],c[12:10],c[6],2'b0};
    wire [11:0] lwsp_off={4'b0,c[3:2],c[12],c[6:4],2'b0};
    wire [11:0] swsp_off={4'b0,c[8:7],c[12:9],2'b0};
    wire [11:0] spn={2'b0,c[10:7],c[12:11],c[5],c[6],2'b0};
    wire [11:0] sp_imm={{3{c[12]}},c[4:3],c[5],c[2],c[6],4'b0};
    wire [20:0] joff={{10{c[12]}},c[8],c[10:9],c[6],c[7],c[2],c[11],c[5:3],1'b0};
    wire [12:0] boff={{5{c[12]}},c[6:5],c[2],c[11:10],c[4:3],1'b0};
    function automatic [31:0] enc_i(input [11:0] k,input [4:0] a,input [2:0] f,input [4:0] d,input [6:0] op);
        enc_i={k,a,f,d,op};
    endfunction
    function automatic [31:0] enc_s(input [11:0] k,input [4:0] b,a,input [6:0] op);
        enc_s={k[11:5],b,a,3'd2,k[4:0],op};
    endfunction
    function automatic [31:0] enc_r(input [6:0] h,input [4:0] b,a,input [2:0] f,input [4:0] d);
        enc_r={h,b,a,f,d,7'h33};
    endfunction
    always_comb begin
        instruction=32'h00000013; illegal=0;
        case({c[1:0],c[15:13]})
            5'b00_000: begin // ADDI4SPN
                illegal=spn==0; instruction=enc_i(spn,2,0,compact_b,7'h13);
            end
            5'b00_010: instruction=enc_i(word_off,compact_a,2,compact_b,7'h03);
            5'b00_110: instruction=enc_s(word_off,compact_b,compact_a,7'h23);
            5'b00_011: begin illegal=!ENABLE_F; instruction=enc_i(word_off,compact_a,2,compact_b,7'h07); end
            5'b00_111: begin illegal=!ENABLE_F; instruction=enc_s(word_off,compact_b,compact_a,7'h27); end
            5'b01_000: instruction=enc_i(ci,rd,0,rd,7'h13); // ADDI / NOP / HINT
            5'b01_001,5'b01_101: instruction={joff[20],joff[10:1],joff[11],joff[19:12],
                                               4'b0,!c[15],7'h6f};
            5'b01_010: instruction=enc_i(ci,0,0,rd,7'h13); // LI
            5'b01_011: begin
                illegal=ci==0;
                if(rd==2) instruction=enc_i(sp_imm,2,0,2,7'h13);
                else instruction={{15{c[12]}},c[6:2],rd,7'h37};
            end
            5'b01_100: begin
                case(c[11:10])
                    0,1: begin // SRLI / SRAI
                        illegal=c[12]; instruction=enc_i({1'b0,c[10],5'b0,c[6:2]},compact_a,5,compact_a,7'h13);
                    end
                    2: instruction=enc_i(ci,compact_a,7,compact_a,7'h13); // ANDI
                    3: begin
                        illegal=c[12]; // RV64 SUBW/ADDW and reserved slots
                        case(c[6:5])
                            0: instruction=enc_r(7'h20,compact_b,compact_a,0,compact_a);
                            1: instruction=enc_r(0,compact_b,compact_a,4,compact_a);
                            2: instruction=enc_r(0,compact_b,compact_a,6,compact_a);
                            3: instruction=enc_r(0,compact_b,compact_a,7,compact_a);
                        endcase
                    end
                endcase
            end
            5'b01_110,5'b01_111: instruction={boff[12],boff[10:5],5'd0,compact_a,2'b0,c[13],
                                                boff[4:1],boff[11],7'h63};
            5'b10_000: begin illegal=c[12]; instruction=enc_i({7'b0,c[6:2]},rd,1,rd,7'h13); end
            5'b10_010: begin illegal=rd==0; instruction=enc_i(lwsp_off,2,2,rd,7'h03); end
            5'b10_110: instruction=enc_s(swsp_off,rs2,2,7'h23);
            5'b10_011: begin illegal=!ENABLE_F; instruction=enc_i(lwsp_off,2,2,rd,7'h07); end
            5'b10_111: begin illegal=!ENABLE_F; instruction=enc_s(swsp_off,rs2,2,7'h27); end
            5'b10_100: begin
                if(rs2!=0) instruction=enc_r(0,rs2,c[12] ? rd : 5'd0,0,rd); // MV / ADD
                else if(rd!=0) instruction=enc_i(0,rd,0,{4'b0,c[12]},7'h67); // JR / JALR
                else if(c[12]) instruction=32'h00100073; // EBREAK
                else illegal=1;
            end
            default: illegal=1;
        endcase
    end
endmodule
