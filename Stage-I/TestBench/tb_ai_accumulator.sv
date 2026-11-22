module tb_ai_accumulator;
    reg clk=0,rst=1,we=0;reg[31:0] d=0;wire[31:0] q;
    always #5 clk=~clk;
    ai_accumulator uut(clk,rst,we,d,q);
    initial begin
        @(negedge clk); if(q!==0)$fatal; rst=0; we=1; d=32'hfffffff0;
        @(negedge clk); if(q!==d)$fatal; we=0;d=123;
        @(negedge clk); if(q!==32'hfffffff0)$fatal;
        $display("PASS tb_ai_accumulator");$finish;
    end
endmodule
