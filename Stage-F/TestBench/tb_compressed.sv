module tb_compressed;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap;logic[31:0] cause;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE(""),.IMEM_BYTES(32)) uut(.clk(clk),.rst(rst),.trap(trap),.trap_cause(cause));
    task half(input integer addr,input logic [15:0] value);
        {uut.u_imem.rom[addr+1],uut.u_imem.rom[addr]}=value;
    endtask
    initial begin
        half(0,16'h4401); // c.li s0,0
        half(2,16'h54fd); // c.li s1,-1
        half(4,16'hc004); // c.sw s1,0(s0)
        half(6,16'h4008); // c.lw a0,0(s0)
        half(8,16'h0505); // c.addi a0,1
        half(10,16'hc111); // c.beqz a0,+4
        half(12,16'h4505); // skipped
        half(14,16'h0000); // reserved
        @(negedge clk);rst=0;
        repeat(20) @(negedge clk);
        if(trap!==1 || cause!==2 || uut.pc_wire!==14 || uut.u_regfile.reg_mem[10]!==0 ||
           uut.u_datamem.data_mem[0]!==32'hffffffff)$fatal(1,"compressed data/control/trap");
        $display("PASS tb_compressed");$finish;
    end
endmodule
