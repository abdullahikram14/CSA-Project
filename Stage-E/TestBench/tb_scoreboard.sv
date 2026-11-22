module tb_scoreboard;reg [5:0] v=7,u=1;reg [29:0] rd={15'd0,5'd0,5'd3,5'd2};wire [31:0] b,p;
scoreboard dut(v,rd,u,b,p);initial begin #1;if(b!==12||p!==4)$fatal;
rd[9:5]=2;u=2;#1;if(b!==4||p!==4)$fatal;v=1;#1;if(b!==4||p!==0)$fatal;
v=0;#1;if(b!==0||p!==0)$fatal;$display("PASS tb_scoreboard");$finish;end endmodule
