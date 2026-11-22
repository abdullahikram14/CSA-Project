module tb_fetch_window;reg [31:0] pc=0;wire [63:0] data;wire [3:0] ok;
fetch_unit #("",10) u(pc,data,ok);integer k;
initial begin for(k=0;k<10;k=k+1)u.rom[k]=k; pc=2;#1;if(data!==64'h0908070605040302||ok!==15)$fatal;
pc=6;#1;if(data!==64'h09080706||ok!==3)$fatal;
pc=32'hfffffffe;#1;if(ok!==0)$fatal;pc=1;#1;if(ok!==0)$fatal;
$display("PASS tb_fetch_window");$finish;end endmodule
