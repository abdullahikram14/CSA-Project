module tb_pair_dependencies; reg we0=1,we1=1,ua=1,ub=1;reg [4:0] d0=2,d1=3,a1=2,b1=4;wire raw,waw;
dependency_checker u(we0,we1,ua,ub,d0,d1,a1,b1,raw,waw);
initial begin #1;if({raw,waw}!==2)$fatal;d1=2;ua=0;#1;if({raw,waw}!==1)$fatal;
b1=2;#1;if({raw,waw}!==3)$fatal;d0=0;b1=0;d1=0;#1;if({raw,waw}!==0)$fatal;
$display("PASS tb_pair_dependencies");$finish;end endmodule
