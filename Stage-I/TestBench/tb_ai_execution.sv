module tb_ai_execution;
    reg [1:0] op; reg [31:0] a,b,acc; wire [31:0] q;
    ai_execution_unit uut(op,a,b,acc,q);
    initial begin
        a=32'h01010101;b=32'h01ff0304;acc=32'hfffffffe;
        op=0;#1;if(q!==7)$fatal;
        op=1;#1;if(q!==5)$fatal;
        op=2;#1;if(q!==0)$fatal;
        op=3;#1;if(q!==acc)$fatal;
        $display("PASS tb_ai_execution");$finish;
    end
endmodule
