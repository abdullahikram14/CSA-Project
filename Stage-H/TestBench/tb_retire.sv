module tb_retire;reg [1:0] valid=3,fault=0;wire [1:0] r,t,w;retire_unit u(valid,fault,2'b11,{5'd1,5'd2},r,t,w);
initial begin #1;if({r,t,w}!==6'b110011)$fatal;
fault=2;#1;if({r,t,w}!==6'b111001)$fatal;fault=1;#1;if({r,t,w}!==6'b010100)$fatal;
valid=2;#1;if(r!==0||w!==0||t!==0)$fatal;$display("PASS tb_retire");$finish;end endmodule
