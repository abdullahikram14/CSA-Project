module tb_pipeline_control;reg r,h,w;wire [3:0] out;
pipeline_control u(r,h,w,out[3],out[2],out[1],out[0]);
integer i;initial begin for(i=0;i<8;i=i+1)begin {r,h,w}=i;#1;
if(out !== (r?4'b0011:w?4'b1100:h?4'b1010:4'b0000)) $fatal;end
$display("PASS tb_pipeline_control");$finish;end endmodule
