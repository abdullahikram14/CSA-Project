`timescale 1ns/1ps
module tb_fp_load_store;
    reg [31:0] insn,base=32'h1004,fs2=32'h7fa01234;
    wire c,err,rd,wr;wire [31:0] addr,data;
    fp_load_store d(insn,base,fs2,c,err,rd,wr,addr,data);
    initial begin
        insn={12'hffc,5'd3,3'd2,5'd1,7'h07};#1;
        if({c,err,rd,wr}!==4'b1010 || addr!==32'h1000)$fatal(1,"FLW signed I immediate");
        insn={7'd0,5'd4,5'd3,3'd2,5'd12,7'h27};#1;
        if({c,err,rd,wr}!==4'b1001 || addr!==32'h1010 || data!==fs2)$fatal(1,"FSW payload/address");
        base=2;#1;if(!err)$fatal(1,"misalignment");
        base=0;insn[14:12]=3;#1;if(!err)$fatal(1,"unsupported double width");
        $display("PASS tb_fp_load_store");$finish;
    end
endmodule
