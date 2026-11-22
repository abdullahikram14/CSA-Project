module tb_issue;reg en=1,h=0,t=0,c=0,s=1,z=0,f=0;reg [1:0] n=2;wire [1:0] out;
issue_unit u(en,n,h,t,c,s,z,f,out);task chk(input [1:0] x);begin #1;if(out!==x)$fatal;end endtask
initial begin chk(2);t=1;chk(1);t=0;h=1;chk(0);h=0;c=1;chk(1);c=0;z=1;chk(1);
z=0;f=1;chk(1);f=0;en=0;chk(1);en=1;s=0;chk(1);n=0;chk(0);
$display("PASS tb_issue");$finish;end endmodule
