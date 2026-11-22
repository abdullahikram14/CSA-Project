`timescale 1ns/1ps
module tb_pipeline_registers;
    reg clk=0,rst=1,stall=0,flush=0,v=0; reg [7:0] d=0;
    wire [3:0] qv; wire [7:0] q[0:3]; always #5 clk=!clk;
    EX_MEM_Register #(.PAYLOAD_WIDTH(8)) r0(.clk(clk),.rst(rst),.stall(stall),.flush(flush),.valid_in(v),.payload_in(d),.valid_out(qv[0]),.payload_out(q[0]));
    ID_EX_Register #(.PAYLOAD_WIDTH(8)) r1(.clk(clk),.rst(rst),.stall(stall),.flush(flush),.valid_in(v),.payload_in(d),.valid_out(qv[1]),.payload_out(q[1]));
    IF_ID_Register #(.PAYLOAD_WIDTH(8)) r2(.clk(clk),.rst(rst),.stall(stall),.flush(flush),.valid_in(v),.payload_in(d),.valid_out(qv[2]),.payload_out(q[2]));
    MEM_WB_Register #(.PAYLOAD_WIDTH(8)) r3(.clk(clk),.rst(rst),.stall(stall),.flush(flush),.valid_in(v),.payload_in(d),.valid_out(qv[3]),.payload_out(q[3]));
    task check(input bit ev,input [7:0] ed); integer k; begin @(posedge clk); #1;
        for(k=0;k<4;k=k+1) if ({qv[k],q[k]} !== {ev,ed}) $fatal(1,"packet register %0d", k);
    end endtask
    initial begin check(0,0);rst=0;v=1;d=8'h5a;check(1,8'h5a);
        stall=1;d=8'ha5;check(1,8'h5a);flush=1;check(0,0);
        stall=0;flush=0;check(1,8'ha5);$display("PASS tb_pipeline_registers");$finish;end
endmodule
