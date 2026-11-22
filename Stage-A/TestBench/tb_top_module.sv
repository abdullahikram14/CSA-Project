module tb_top_module;
    timeunit 1ns; timeprecision 1ps;
    logic clk=0,rst=1,trap; logic [31:0] cause;
    always #5 clk=~clk;
    top_module #(.IMEM_FILE("rv32i.mem")) uut(clk,rst,trap,cause);
    task step(input logic [31:0] at,input integer dest,input logic [31:0] expected);
        if(uut.pc_wire!==at || trap!==0) $fatal(1,"expected pc %h got %h trap %b",at,uut.pc_wire,trap);
        @(negedge clk);
        if(uut.u_regfile.reg_mem[dest]!==expected) $fatal(1,"pc=%h x%0d=%h expected=%h",at,dest,uut.u_regfile.reg_mem[dest],expected);
    endtask
    initial begin
        @(negedge clk); rst=0;
        step(32'd0,1,32'hfffffff0); // addi x1,x0,-16
        step(32'd4,2,32'h00000003); // addi x2,x0,3
        step(32'd8,3,32'hfffffff3); // add
        step(32'd12,3,32'hffffffed); // sub
        step(32'd16,3,32'hffffff80); // sll
        step(32'd20,3,32'h00000001); // slt
        step(32'd24,3,32'h00000000); // sltu
        step(32'd28,3,32'hfffffff3); // xor
        step(32'd32,3,32'h1ffffffe); // srl
        step(32'd36,3,32'hfffffffe); // sra
        step(32'd40,3,32'hfffffff3); // or
        step(32'd44,3,32'h00000000); // and
        step(32'd48,3,32'hffffffc0); // slli
        step(32'd52,3,32'h00000001); // slti
        step(32'd56,3,32'h00000000); // sltiu
        step(32'd60,3,32'h0000000f); // xori
        step(32'd64,3,32'h3ffffffc); // srli
        step(32'd68,3,32'hfffffffc); // srai
        step(32'd72,3,32'hfffffff3); // ori
        step(32'd76,3,32'h00000000); // andi
        step(32'd80,4,32'habcde000); // lui
        step(32'd84,5,32'h00001054); // auipc
        step(32'd88,0,32'h00000000); // sw
        step(32'd92,6,32'hfffffff0); // lw
        step(32'd96,6,32'hffffffff); // lb
        step(32'd100,6,32'h000000ff); // lbu
        step(32'd104,6,32'hfffffff0); // lh
        step(32'd108,6,32'h0000fff0); // lhu
        step(32'd112,0,32'h00000000); // sb
        step(32'd116,0,32'h00000000); // sh
        step(32'd120,6,32'h03ff0003); // lw after partial stores
        step(32'd124,0,32'h00000000); // beq
        step(32'd132,0,32'h00000000); // beq fall-through
        step(32'd136,7,32'h00000001); // increment path signature
        step(32'd140,0,32'h00000000); // bne
        step(32'd148,0,32'h00000000); // bne fall-through
        step(32'd152,7,32'h00000002); // increment path signature
        step(32'd156,0,32'h00000000); // blt
        step(32'd164,0,32'h00000000); // blt fall-through
        step(32'd168,7,32'h00000003); // increment path signature
        step(32'd172,0,32'h00000000); // bge
        step(32'd180,0,32'h00000000); // bge fall-through
        step(32'd184,7,32'h00000004); // increment path signature
        step(32'd188,0,32'h00000000); // bltu
        step(32'd196,0,32'h00000000); // bltu fall-through
        step(32'd200,7,32'h00000005); // increment path signature
        step(32'd204,0,32'h00000000); // bgeu
        step(32'd212,0,32'h00000000); // bgeu fall-through
        step(32'd216,7,32'h00000006); // increment path signature
        step(32'd220,8,32'h000000e0); // jal
        step(32'd228,9,32'h000000f1); // odd jump target
        step(32'd232,10,32'h000000ec); // jalr
        step(32'd240,0,32'h00000000); // fence
        @(negedge clk); if(trap!==1 || cause!==11) $fatal(1,"ECALL");
        rst=1;
        {uut.u_imem.rom[3],uut.u_imem.rom[2],uut.u_imem.rom[1],uut.u_imem.rom[0]}=32'h00100073;
        @(negedge clk);rst=0; @(negedge clk);if(trap!==1 || cause!==3) $fatal(1,"EBREAK");
        $display("PASS tb_top_module"); $finish;
    end
endmodule
