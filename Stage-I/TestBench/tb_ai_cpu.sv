module tb_ai_cpu;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1;
    always #5 clk=~clk;
    wire trap0;wire [31:0] cause0;
    top_module #(.IMEM_FILE("ai_program.mem"),.ENABLE_F(1),.DUAL_ISSUE(1)) core0(.clk(clk),.rst(rst),.trap(trap0),.trap_cause(cause0));
    initial begin
        repeat(3) @(negedge clk);rst=0;
        repeat(400) @(negedge clk);
        if(trap0!==1 || cause0!==3)$fatal(1,"trap signature");
        if(core0.u_regfile.reg_mem[8]!==32'hfffffffb) $fatal(1,"x8 issue width instance 0");
        if(core0.u_regfile.reg_mem[9]!==32'hfffffffb) $fatal(1,"x9 issue width instance 0");
        if(core0.u_regfile.reg_mem[10]!==32'hfffffff6) $fatal(1,"x10 issue width instance 0");
        if(core0.u_regfile.reg_mem[11]!==32'hfffffff6) $fatal(1,"x11 issue width instance 0");
        if(core0.u_regfile.reg_mem[12]!==32'h00000000) $fatal(1,"x12 issue width instance 0");
        if(core0.u_regfile.reg_mem[13]!==32'h00000000) $fatal(1,"x13 issue width instance 0");
        $display("PASS tb_ai_cpu");$finish;
    end
endmodule
