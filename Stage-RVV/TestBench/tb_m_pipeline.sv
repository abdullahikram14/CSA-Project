module tb_m_pipeline;
    timeunit 1ns; timeprecision 1ps;
    reg clk=0,rst=1;always #5 clk=~clk;
    wire trap;wire [31:0] cause;
    wire [1:0] v,tr,we;
    wire [63:0] value,pc,raw,insn;wire[9:0] rd;
    top_module #(.IMEM_FILE("m_pipeline.mem")) dut(clk,rst,trap,cause,v,tr,we,pc,raw,insn,value,rd);
    integer cycles,seen,waits,l;
    reg[31:0] regs[0:31];
    initial begin
        for(integer r=0;r<32;r++) regs[r]=0;
        repeat(3) @(negedge clk);rst=0;cycles=0;seen=0;waits=0;
        while(!trap && cycles<300)begin
            @(posedge clk);cycles++;
            if(dut.execute_wait)waits++;
            for(l=0;l<2;l++)if(v[l])begin
                if(pc[32*l+:32]!==seen*4)$fatal(1,"M retire order at %d",seen);
                seen++;
                if(we[l])regs[rd[l*5+:5]]=value[l*32+:32];
            end
        end
        if(!trap || cause!==3 || seen!=16 || waits<64 ||
           regs[3]!==-60 || regs[4]!==-6 || regs[5]!==-2 || regs[6]!==-66 ||
           regs[7]!==32'hffffffff || regs[8]!==-20 || regs[9]!==-1 ||
           regs[10]!==-1 || regs[11]!==2 || regs[12]!==32'h5555554e ||
           regs[13]!==2 || regs[14]!==-66 || regs[15]!==0)
           $fatal(1,"M result/stall/trap mismatch retired=%d cycles=%d cause=%h",seen,cycles,cause);
        $display("PASS tb_m_pipeline retired_events=%0d execute_wait_cycles=%0d",seen,waits);$finish;
    end
endmodule
