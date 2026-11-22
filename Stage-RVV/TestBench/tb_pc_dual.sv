module tb_pc_dual;reg clk=0,rst=1,r=0,a=0,two=1;reg [2:0] l0=2,l1=4;wire [31:0] pc;
pc_control u(clk,rst,r,a,32'd18,l0,l1,two,pc);always #5 clk=!clk;
task step(input [31:0] expected);begin @(posedge clk);#1;if(pc!==expected)$fatal;end endtask
initial begin step(0);rst=0;a=1;step(6);l0=4;step(14);a=0;step(14);r=1;step(18);
r=0;a=1;l0=2;l1=2;step(22);two=0;step(24);$display("PASS tb_pc_dual");$finish;end endmodule
