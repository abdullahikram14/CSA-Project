module tb_dual_decode; reg [31:0] a=32'h003100b3,b=32'h021101b3;
wire [9:0] ra,rb,rd;wire [1:0] ua,ub,we,s,ser;dual_decoder u(a,b,ra,rb,rd,ua,ub,we,s,ser);
initial begin #1;if(ra!=={5'd2,5'd2}||rb!=={5'd1,5'd3}||rd!=={5'd3,5'd1}||s!==1||ser!==2||ua!==3||ub!==3)$fatal;
b=32'h000000b7;#1;if(s!==3||ua[1]||ub[1])$fatal;$display("PASS tb_dual_decode");$finish;end endmodule
