module tb_vector_memory;
    timeunit 1ns; timeprecision 1ps;
    reg clk=0,rst=1,valid=0,store=0,unmasked=0;
    reg [31:0] base='h1000;
    reg [1:0] sew=0;
    reg [4:0] vl=4; reg [6:0] vstart=1;
    reg [127:0] source=128'hff335577, mask=128'h5;
    wire preview,request,we,done,fault;
    wire [3:0] cause; wire [6:0] fault_index;
    wire [31:0] addr,data;
    wire [2:0] size;
    wire [127:0] result;
    reg [31:0] read_data;
    integer accesses=0;
    always #5 clk=~clk;
    // A synchronous read path, as in Stage J's scratchpad.
    always @(posedge clk) begin
        if(preview) read_data <= addr;
        if(request) accesses <= accesses+1;
    end
    vector_memory dut(clk,rst,valid,1'b1,store,base,sew,vl,vstart,unmasked,source,mask,
        preview,request,we,addr,data,size,read_data,addr=='h1003,done,fault,cause,fault_index,result);

    task complete;
        for(integer cycle=0; !done && cycle<100; cycle++) @(negedge clk);
        if(!done)$fatal(1,"vector memory watchdog");
    endtask
    initial begin
        @(negedge clk); rst=0; valid=1;
        complete();
        if(fault || accesses!=1 || result!==128'hff025577)$fatal(1,"masked load");

        valid=0; @(negedge clk);
        valid=1; unmasked=1;
        complete();
        if(!fault || cause!=5 || fault_index!=3 || accesses!=4 ||
           result!==128'hff020177)$fatal(1,"load fault prefix");

        valid=0; @(negedge clk);
        valid=1; store=1; sew=2; base='h1001; vstart=0;
        complete();
        if(!fault || cause!=6 || fault_index!=0 || accesses!=4)$fatal(1,"misaligned store");
        $display("PASS tb_vector_memory"); $finish;
    end
endmodule
