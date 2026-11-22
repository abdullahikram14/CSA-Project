module tb_mixed_image;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap;logic[31:0] cause;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE("mixed.mem")) uut(.clk(clk),.rst(rst),.trap(trap),.trap_cause(cause));
    initial begin
        @(negedge clk);rst=0;repeat(30) @(negedge clk);
        if(trap!==1 || cause!==3 || uut.u_regfile.reg_mem[1]!==14 ||
           uut.u_regfile.reg_mem[10]!==21 || uut.u_datamem.data_mem[0]!==19)$fatal;
        $display("PASS tb_mixed_image");$finish;
    end
endmodule
