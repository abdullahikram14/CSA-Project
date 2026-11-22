module tb_ai_decoder;
    reg [31:0] i;wire ok,we;wire[1:0] op;
    ai_decoder uut(i,ok,op,we);
    initial begin
        for(int k=0;k<8;k++)begin i='h0b | k<<12; #1;
            if(ok !== (k<4) || we !== (k==1||k==2))$fatal;
        end
        i=32'h0010200b;#1;if(ok)$fatal;
        i=32'h0200000b;#1;if(ok)$fatal;
        $display("PASS tb_ai_decoder");$finish;
    end
endmodule
