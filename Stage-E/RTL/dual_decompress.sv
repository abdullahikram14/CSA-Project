module dual_decompress #(parameter ENABLE_F=0)(input wire [63:0] window,
    input wire [3:0] half_ok,output wire [31:0] raw0,raw1,insn0,insn1,
    output wire [2:0] len0,len1,output wire ill0,ill1,fault0,fault1);
    wire c0=window[1:0]!=2'b11;
    wire [31:0] next_word=c0?window[47:16]:window[63:32];
    wire c1=next_word[1:0]!=2'b11;wire [31:0] expand0,expand1;wire bad0,bad1;
    compressed_decoder #(.ENABLE_F(ENABLE_F)) dec0(window[15:0],expand0,bad0);
    compressed_decoder #(.ENABLE_F(ENABLE_F)) dec1(next_word[15:0],expand1,bad1);
    assign len0=c0?2:4;assign len1=c1?2:4;
    assign raw0=c0?{16'd0,window[15:0]}:window[31:0];
    assign raw1=c1?{16'd0,next_word[15:0]}:next_word;
    assign insn0=c0?expand0:raw0;assign insn1=c1?expand1:raw1;
    assign ill0=c0&&bad0;assign ill1=c1&&bad1;
    assign fault0=!half_ok[0]||(!c0&&!half_ok[1]);
    assign fault1=c0?(!half_ok[1]||(!c1&&!half_ok[2])):(!half_ok[2]||(!c1&&!half_ok[3]));
endmodule
