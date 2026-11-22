module tb_dual_decompress;reg [63:0] win;reg [3:0] ok;wire [31:0] r0,r1,i0,i1;wire [2:0] l0,l1;wire b0,b1,f0,f1;
dual_decompress u(win,ok,r0,r1,i0,i1,l0,l1,b0,b1,f0,f1);
initial begin ok=7;win=64'h0000007001930001;#1;
if(l0!==2||l1!==4||i0!==32'h13||i1!==32'h00700193||b0||b1||f0||f1)$fatal;
ok=3;#1;if(!f1||f0)$fatal;win=64'h0000000100700193;ok=7;#1;
if(l0!==4||l1!==2||i1!==32'h13||f1)$fatal;
win=0;#1;if(!b0||!b1)$fatal;$display("PASS tb_dual_decompress");$finish;end endmodule
