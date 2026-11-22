module tb_forward; reg [4:0] src;reg m,w;wire [31:0] value;
forwarding_unit u(src,32'd3,m,w,5'd2,5'd2,32'd5,32'd7,value);
initial begin src=2; m=1;w=1;#1;if(value!==5)$fatal;
m=0;#1;if(value!==7)$fatal;w=0;#1;if(value!==3)$fatal;
src=0;#1;if(value!==0)$fatal;$display("PASS tb_forward");$finish;end endmodule
