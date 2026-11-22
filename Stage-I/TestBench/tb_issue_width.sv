`timescale 1ns/1ps
module tb_issue_width;
    reg clk=0,rst=1;always #5 clk=~clk;
    wire [1:0] v0,v1;wire [63:0] p0,p1;wire [1:0] f0,f1;
    wire t0,t1; integer n0=0,n1=0,pairs=0,cycle=0,finish0=-1,finish1=-1;
    top_module #(.DUAL_ISSUE(0),.IMEM_FILE(""),.IMEM_BYTES(96)) scalar(.clk(clk),.rst(rst),
        .trap(t0),.retire_valid(v0),.retire_trap(f0),.retire_pc(p0));
    top_module #(.DUAL_ISSUE(1),.IMEM_FILE(""),.IMEM_BYTES(96)) pair(.clk(clk),.rst(rst),
        .trap(t1),.retire_valid(v1),.retire_trap(f1),.retire_pc(p1));
    initial begin
        for(int i=0;i<17;i++)begin
            reg[31:0] w;
            // Independent immediates produce 16 unique data signatures.
            w=i==16?32'h00100073:((i+1)<<20)|((i+1)<<7)|32'h13;
            for(int j=0;j<4;j++)begin scalar.u_imem.rom[4*i+j]=w[j*8+:8];pair.u_imem.rom[4*i+j]=w[j*8+:8];end
        end
        repeat(2)@(negedge clk);rst=0;
        repeat(80)begin
            @(posedge clk);cycle++;
            if(v0[1]!==0)$fatal(1,"scalar issued younger lane");
            if(v0[0])begin if(p0[31:0]!==4*n0 || f0[0]!==(n0==16))$fatal(1,"scalar trace");n0++;end
            if(v1==3)pairs++;
            for(int l=0;l<2;l++)if(v1[l]) begin
                if(p1[32*l+:32]!==4*n1 || f1[l]!==(n1==16))$fatal(1,"dual trace");
                n1++;
            end
            if(finish0<0 && t0)finish0=cycle;
            if(finish1<0 && t1)finish1=cycle;
            if(t0 && t1)begin
                if(n0!=17 || n1!=17 || pairs<1 || finish1>=finish0)$fatal(1,"dual throughput");
                for(int i=1;i<=16;i++)
                    if(scalar.u_regfile.reg_mem[i]!==i || pair.u_regfile.reg_mem[i]!==i)$fatal(1,"writeback");
                $display("PASS tb_issue_width: single=%0d cycles dual=%0d cycles pairs=%0d",finish0,finish1,pairs);$finish;
            end
        end
        $fatal(1,"watchdog");
    end
endmodule
