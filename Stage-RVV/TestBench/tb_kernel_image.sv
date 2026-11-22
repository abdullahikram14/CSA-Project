// Execute the compiled RV32IMC matrix + convolution self-test with XDOTP4.
module tb_kernel_image;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap;wire [31:0] cause;int cycles=0;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE("kernels.mem"),.IMEM_BYTES(4096),.DMEM_WORDS(1024))
        dut(.clk(clk),.rst(rst),.trap(trap),.trap_cause(cause));
    initial begin
        #1; $readmemb("kernel_data.mem",dut.u_datamem.data_mem);
        repeat(3) @(negedge clk);rst=0;
        while(!trap && cycles<20000) begin @(negedge clk);cycles++; end
        if(trap!==1 || cause!==3 || dut.u_regfile.reg_mem[10]!==0)$fatal(1,"kernel C self-test failed or timed out");
        $display("PASS tb_kernel_image cycles=%0d",cycles);$finish;
    end
endmodule
