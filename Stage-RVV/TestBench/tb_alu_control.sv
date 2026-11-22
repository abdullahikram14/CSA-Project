module tb_alu_control;
    timeunit 1ns; timeprecision 1ps;
    logic [1:0] mode; logic [2:0] f; logic [6:0] high; logic [3:0] op; logic bad;
    logic legal;
    ALUControl dut(mode,f,high,op,bad);
    initial begin
        for(int m=2;m<4;m++) for(int i=0;i<8;i++) for(int h=0;h<128;h++) begin
            mode=m; f=i; high=h; #1;
            legal=(m==3 && i!=1 && i!=5) || h==0 || (h==32 && (i==5 || (i==0 && m==2)));
            if(bad!==!legal) $fatal(1,"illegal bit at %d %d %d",m,i,h);
        end
        mode=3;high=127;f=0; #1;if(op!==2) $fatal(1,"negative ADDI");
        mode=2;high=32;#1;if(op!==6) $fatal(1,"SUB");
        $display("PASS tb_alu_control"); $finish;
    end
endmodule
