`timescale 1ns/1ps
module tb_csr_unit;
    reg clk=0,rst=1,commit=0,accrue=0;always #5 clk=~clk;
    reg [31:0] insn,x;reg [7:0] cv;reg [4:0] flags=0;
    wire c,bad,w;wire [2:0] frm;wire [31:0] r;wire [7:0] nv;
    csr_unit d(clk,rst,insn,x,c,bad,r,w,nv,commit,cv,accrue,flags,frm);
    function automatic [31:0] cs(input [11:0] addr,input [2:0] f,input [4:0] rs);
        cs={addr,rs,f,5'd1,7'h73};
    endfunction
    task update(input [31:0] word, source,old, expected);
        begin insn=word;x=source;#1;
            if(!c || bad || !w || r!==old || nv!==expected[7:0])$fatal(1,"CSR transaction %h",word);
            cv=nv;commit=1;@(negedge clk);commit=0;
        end
    endtask
    initial begin
        @(negedge clk);rst=0;
        update(cs(3,1,2),32'h6b,0,8'h6b);
        update(cs(1,2,2),16,11,8'h7b);
        update(cs(1,3,2),3,27,8'h78);
        update(cs(2,5,1),0,3,8'h38);
        update(cs(1,6,2),0,24,8'h3a);
        update(cs(1,7,24),0,26,8'h22);
        accrue=1;flags=5;@(negedge clk);accrue=0;insn=cs(1,2,0);#1;
        if(w || r!==7 || frm!==1)$fatal(1,"read-only mask and sticky flags");
        insn=cs(12'h999,2,0);#1;if(!bad)$fatal(1,"unknown CSR");
        $display("PASS tb_csr_unit");$finish;
    end
endmodule
