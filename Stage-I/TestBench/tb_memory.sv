module tb_memory;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=0,r=0,w=0;logic [2:0] f; logic [31:0] a,d,q; logic fault;
    always #5 clk=~clk;
    data_memory #(.depth(2),.INIT_FILE("")) dut(clk,rst,r,w,f,a,d,q,fault);
    task store(input integer addr,kind,input logic [31:0] v,input bit invalid);
        @(negedge clk);a=addr;f=kind;d=v;w=1;r=0;#1;if(fault!==invalid) $fatal;
        @(negedge clk);w=0;
    endtask
    task load(input integer addr,kind,input logic [31:0] wanted,input bit invalid);
        a=addr;f=kind;r=1;#1;if(fault!==invalid || q!==wanted) $fatal(1,"read addr=%h f=%d q=%h",a,f,q);
    endtask
    initial begin
        store(4,2,'h11223344,0);store(5,0,'hff,0);store(6,1,'h8077,0);
        load(4,2,'h8077ff44,0);load(5,0,'1,0);load(5,4,255,0);
        load(6,1,'hffff8077,0);load(6,5,'h8077,0);
        store(5,1,0,1);load(4,2,'h8077ff44,0);load(5,2,0,1);load(8,0,0,1);
        $display("PASS tb_memory"); $finish;
    end
endmodule
