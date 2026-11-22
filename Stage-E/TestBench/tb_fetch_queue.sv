module tb_fetch_queue;reg clk=0,rst=1,flush=0,push=0;reg [1:0] pop=0,n=2;
reg [7:0] a=7,b=8;wire [7:0] h,t;wire [1:0] count;wire ready;
fetch_queue #(8) u(clk,rst,flush,pop,push,n,a,b,count,h,t,ready);always #5 clk=!clk;
task tick;begin @(posedge clk);#1;end endtask
initial begin tick;rst=0;push=1;tick;if(count!==2||h!==7||t!==8)$fatal;
pop=1;a=9;b=10;#1;if(ready)$fatal;tick;if(count!==1||h!==8)$fatal;
tick;if(count!==2||h!==9||t!==10)$fatal;
flush=1;tick;if(count!==0)$fatal;$display("PASS tb_fetch_queue");$finish;end endmodule
