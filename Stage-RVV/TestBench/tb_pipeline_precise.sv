`timescale 1ns/1ps
module tb_pipeline_precise;
    reg clk=0,rst=1;always #5 clk=~clk;
    wire [1:0] valid,fault; wire [63:0] pc; wire trap; wire [31:0] cause;
    top_module #(.IMEM_BYTES(64),.IMEM_FILE("")) uut(.clk(clk),.rst(rst),.trap(trap),
        .trap_cause(cause),.retire_valid(valid),.retire_trap(fault),.retire_pc(pc));
    task automatic word(input integer addr,input reg [31:0] w);
        for(integer j=0;j<4;j++) uut.u_imem.rom[addr+j]=w[8*j+:8];
    endtask
    initial begin
        word(0,32'h00930085); // c.addi x1,1; low half of addi x1,x1,1
        word(2,32'h00108093);
        word(6,32'h00102023); // sw x1,0(x0)
        word(10,32'h00002103); // lw x2,0(x0)
        word(14,32'h002101b3); // add x3,x2,x2 (load-use)
        word(18,32'h00000463); // beq x0,x0,+8
        word(22,32'h00102223); // wrong-path store at word 1
        word(26,32'h00102283); // lw x5,1(x0) : misaligned
        word(30,32'h05500313); // younger instruction may not commit
        word(34,32'h00102223); // younger store may not commit
        repeat(2) @(negedge clk);
        uut.u_datamem.data_mem[1]=32'habcd1234;rst=0;
        repeat(100) begin
            @(negedge clk);
            if(trap)begin
                if(cause!==4 || uut.u_regfile.reg_mem[1]!==2 || uut.u_regfile.reg_mem[2]!==2 ||
                   uut.u_regfile.reg_mem[3]!==4 || uut.u_regfile.reg_mem[5]!==0 ||
                   uut.u_regfile.reg_mem[6]!==0 || uut.u_datamem.data_mem[1]!==32'habcd1234)
                    $fatal(1,"signature/cause mismatch");
                repeat(3)begin @(negedge clk);if(valid!==0)$fatal(1,"younger retire after fault");end
                $display("PASS tb_pipeline_precise");$finish;
            end
        end
        $fatal(1,"pipeline failed to trap");
    end
endmodule
