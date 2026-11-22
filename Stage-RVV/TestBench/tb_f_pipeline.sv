module tb_f_pipeline;
    timeunit 1ns; timeprecision 1ps;
    reg clk=0,rst=1;always #5 clk=~clk;
    wire trap;wire[31:0] cause;wire[1:0] v,tr,we;
    wire[63:0] pc,raw,insn,value;wire[9:0] rd;
    top_module #(.IMEM_FILE("f_pipeline.mem")) dut(clk,rst,trap,cause,v,tr,we,pc,raw,insn,value,rd);
    int seen,next_pc,cycles,waits; reg[31:0] regs[0:31];
    initial begin
        for(integer i=0;i<32;i++)regs[i]=0;
        repeat(3)@(negedge clk);rst=0;seen=0;next_pc=0;cycles=0;waits=0;
        while(!trap && cycles<500)begin
            @(posedge clk);cycles++;if(dut.execute_wait)waits++;
            for(integer l=0;l<2;l++)if(v[l])begin
                if(pc[32*l+:32]!==next_pc)$fatal(1,"FP order %0d",seen);
                next_pc+=(raw[32*l+:2]==3 ? 4 : 2);seen++;
                if(we[l])regs[rd[5*l+:5]]=value[32*l+:32];
            end
        end
        if(!trap || cause!==3 || seen!=26 || waits<8 ||
           regs[5]!==5 || regs[6]!==32'h40a00000 || regs[7]!==8 ||
           regs[9]!==8 || regs[10]!==32'h60 || regs[11]!==32'h40a00000 ||
           dut.extension.fregs.regs[0]!==32'h3f800000)
           $fatal(1,"FP pipeline state retired=%d cause=%h a=%h b=%h flags=%h fcsr=%h c=%h",seen,cause,regs[5],regs[6],regs[7],regs[10],regs[11]);
        $display("PASS tb_f_pipeline retired_events=%0d execute_wait_cycles=%0d",seen,waits);$finish;
    end
endmodule
