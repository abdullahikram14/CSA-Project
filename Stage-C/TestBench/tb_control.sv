module tb_control;
    timeunit 1ns; timeprecision 1ps;
    logic [6:0] opcode,h; logic [2:0] f; logic [1:0] mode;
    logic br,ld,mtr,st,src,we,j,jr,u,pc,bad,env;
    ControlUnit dut(opcode,f,h,mode,br,ld,mtr,st,src,we,j,jr,u,pc,bad,env);
    initial begin
        f=0;h=0;opcode='h17; #1;if({we,u,pc}!==3'b111) $fatal;
        opcode='h37;#1;if({we,u,pc}!==3'b110) $fatal;
        opcode='h6f;#1;if({j,jr,we}!==3'b101) $fatal;
        opcode='h67;#1;if({j,jr,we}!==3'b011) $fatal;
        f=1;#1;if({bad,we,jr}!==3'b100) $fatal;
        opcode='h63; f=7;#1;if({bad,br}!==2'b01) $fatal;
        opcode='h03;f=6;#1;if({bad,ld,we}!==3'b100) $fatal;
        opcode='h23;f=3;#1;if({bad,st}!==2'b10) $fatal;
        opcode='h0f;f=0;#1;if({bad,we,st}!==0) $fatal;
        opcode='h73;#1;if(env!==1) $fatal;
        opcode=0;#1;if({bad,we,st,br}!==4'b1000) $fatal;
        $display("PASS tb_control"); $finish;
    end
endmodule
