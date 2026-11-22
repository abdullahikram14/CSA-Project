module tb_paired_regs;reg clk=0,rst=1,h=0,c=0;reg [1:0] v=3;reg [15:0] d=16'h7713;wire [1:0] qv;wire [15:0] q;
paired_register #(8,1) u(clk,rst,h,c,v,d,qv,q);always #5 clk=!clk;
task tick;begin @(posedge clk);#1;end endtask initial begin tick;rst=0;tick;if(q!==d||qv!==3)$fatal;
h=1;d=99;v=1;tick;if(q!==16'h7713||qv!==3)$fatal;c=1;tick;if(qv!==0)$fatal;
h=0;c=0;tick;if(q!==99||qv!==1)$fatal;$display("PASS tb_paired_regs");$finish;end endmodule
