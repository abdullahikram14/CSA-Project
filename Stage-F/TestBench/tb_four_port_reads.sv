module tb_four_port_reads;reg clk=0,rst=1;reg [4:0] a=2,b=3;wire [31:0] ra,rb,rc,rd;
RegesterFIle u(clk,rst,5'd2,5'd3,1'b1,a,32'd11,ra,rb,5'd0,5'd2,1'b1,b,32'd9,rc,rd);always #5 clk=!clk;
task tick;begin @(posedge clk);#1;end endtask initial begin tick;rst=0;tick;
if(ra!==11||rb!==9||rc!==0||rd!==11)$fatal;b=2;tick;if(ra!==9)$fatal;
a=0;b=0;tick;if(rc!==0)$fatal;$display("PASS tb_four_port_reads");$finish;end endmodule
