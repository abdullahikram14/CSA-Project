module tb_alu_lanes;reg [31:0] i=32'h002080b3;wire [31:0] w0,w1,addr,pc;
wire we0,l,s,t,b,e,we1,b1;alu_lane0 u(i,32'd8,32'd7,32'd9,3'd4,w0,addr,pc,we0,l,s,t,b,e);
alu_lane1 v(i,32'd8,32'd7,32'd9,3'd4,w1,we1,b1);
initial begin #1;if(w0!==16||w1!==16||!we0||!we1||b1)$fatal;
i=32'h00001097;#1;if(w0!==4104||w1!==4104)$fatal;
i=32'h0000006f;#1;if(!b1||!t||w0!==12)$fatal;$display("PASS tb_alu_lanes");$finish;end endmodule
