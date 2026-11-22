module tb_jump_trap;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap; logic [31:0] cause;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE(""),.IMEM_BYTES(128)) uut(.clk(clk),.rst(rst),.trap(trap),.trap_cause(cause));
    task put(input integer at,input logic [31:0] ins);
        for(int b=0;b<4;b++) uut.u_imem.rom[at+b]=ins[8*b+:8];
    endtask
    initial begin
        put(0,32'h008000ef); // JAL x1, +8
        put(4,32'h00100113); // skipped
        put(8,32'hfed00193); // ADDI x3,x0,-19
        put(12,32'hffffffff);
        @(negedge clk); rst=0;
        repeat(24) @(negedge clk);
        if(trap!==1 || cause!==2 || uut.pc_wire!==12 || uut.u_regfile.reg_mem[1]!==4 ||
           uut.u_regfile.reg_mem[2]!==0 || uut.u_regfile.reg_mem[3]!==-19) $fatal;
        $display("PASS tb_jump_trap"); $finish;
    end
endmodule
