module tb_forward_pair;reg [4:0] src=2;reg [1:0] me=3,we=3;wire [31:0] v;
forward_pair u(src,32'd19,me,we,{5'd2,5'd2},{5'd2,5'd2},{32'd17,32'd13},{32'd11,32'd7},v);
initial begin #1;if(v!==17)$fatal;me=1;#1;if(v!==13)$fatal;me=0;#1;if(v!==11)$fatal;
we=1;#1;if(v!==7)$fatal;src=0;#1;if(v!==0)$fatal;$display("PASS tb_forward_pair");$finish;end endmodule
