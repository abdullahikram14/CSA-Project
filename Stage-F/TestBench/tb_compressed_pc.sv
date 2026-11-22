module tb_compressed_pc;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap;logic [31:0] cause;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE(""),.IMEM_BYTES(32)) uut(.clk(clk),.rst(rst),.trap(trap),.trap_cause(cause));
    task half(input integer addr,input logic [15:0] value);
        {uut.u_imem.rom[addr+1],uut.u_imem.rom[addr]}=value;
    endtask
    initial begin
        half(0,16'h2019); // c.jal +6: link x1=2
        half(2,16'h0013);half(4,16'h7770); // skipped
        half(6,16'h016f);half(8,16'h0060); // jal x2,+6: link x2=10
        half(10,16'h4285); // skipped: c.li x5,1
        half(12,16'h9002); // c.ebreak
        @(negedge clk);rst=0;repeat(16) @(negedge clk);
        if(trap!==1 || cause!==3 || uut.pc_wire!==12 || uut.u_regfile.reg_mem[1]!==2 ||
            uut.u_regfile.reg_mem[2]!==10 || uut.u_regfile.reg_mem[5]!==0) $fatal;
        $display("PASS tb_compressed_pc");$finish;
    end
endmodule
