`timescale 1ns/1ps
module tb_fpu;
    reg clk=0,rst=1,start=0;always #5 clk=~clk;
    reg [31:0] insn,a,b,c,xi;reg [2:0] frm=0;
    wire claimed,illegal,iw,busy,done;wire [31:0] y;wire [4:0] flags;
    fpu d(clk,rst,start,insn,a,b,c,xi,frm,claimed,illegal,iw,busy,done,y,flags);
    function automatic [31:0] op(input [6:0] f,input [4:0] rs2,input [2:0] rm);
        op={f,rs2,5'd0,rm,5'd1,7'h53};
    endfunction
    task check(input [31:0] i,x,z,w,expected,input [4:0] exception,input integer_dest);
        integer n;
        begin
            @(negedge clk);insn=i;a=x;b=z;c=w;xi=x;start=1;#1;
            if(!claimed||illegal||iw!==integer_dest)$fatal(1,"decode %h",i);
            @(negedge clk);start=0;n=0;
            while(!done && n<40)begin @(negedge clk);n=n+1;end
            if(!done||y!==expected||flags!==exception)
                $fatal(1,"op %h expected %h %h got %h %h",i,expected,exception,y,flags);
        end
    endtask
    localparam ONE=32'h3f800000,TWO=32'h40000000,INF=32'h7f800000,Q=32'h7fc00000;
    initial begin
        @(negedge clk);rst=0;
        check(op(0,1,0),ONE,TWO,0,32'h40400000,0,0);
        check(op(4,1,0),ONE,TWO,0,32'hbf800000,0,0);
        check(op(8,1,0),32'h80000000,TWO,0,32'h80000000,0,0);
        check(op(8,1,0),32'h7f7fffff,TWO,0,INF,5'b00101,0);
        check(op(8,1,0),32'h00000001,32'h3f000000,0,0,5'b00011,0);
        check(op(12,1,0),ONE,TWO,0,32'h3f000000,0,0);
        check(op(12,1,0),ONE,0,0,INF,5'b01000,0);
        check(op(44,0,0),32'h40800000,0,0,TWO,0,0);
        check(op(44,0,0),32'hbf800000,0,0,Q,5'b10000,0);
        // (1 + 2^-23)*(1 - 2^-23) - 1 is exactly -2^-46 when fused.
        check(32'h00000047,32'h3f800001,32'h3f7ffffe,ONE,32'ha8800000,0,0);
        check(32'h00000043,ONE,TWO,ONE,32'h40400000,0,0);
        check(32'h0000004b,ONE,TWO,ONE,32'hbf800000,0,0);
        check(32'h0000004f,ONE,TWO,ONE,32'hc0400000,0,0);
        check(op(7'h10,1,1),ONE,0,0,32'hbf800000,0,0);
        check(op(7'h14,1,0),0,32'h80000000,0,32'h80000000,0,0);
        check(op(7'h14,1,1),Q,TWO,0,TWO,0,0);
        check(op(7'h50,1,0),ONE,TWO,0,1,0,1);
        check(op(7'h50,1,2),Q,Q,0,0,0,1);
        check(op(7'h50,1,1),Q,TWO,0,0,16,1);
        check(op(7'h60,0,0),Q,0,0,32'h7fffffff,16,1);
        check(op(7'h60,1,1),32'hbf800000,0,0,0,16,1);
        check(op(7'h68,0,0),-3,0,0,32'hc0400000,0,0);
        check(op(7'h68,1,3),32'h01000001,0,0,32'h4b800001,1,0);
        check(op(7'h70,0,1),32'h7f800001,0,0,256,0,1);
        check(op(7'h78,0,0),32'h7fc01234,0,0,32'h7fc01234,0,0);
        frm=2;check(op(7'h60,0,7),32'hbfc00000,0,0,-2,1,1);
        @(negedge clk);insn=op(7'h60,2,0);#1;if(!illegal)$fatal(1,"reserved convert");
        frm=6;insn=op(0,2,7);#1;if(!illegal)$fatal(1,"reserved dynamic rounding mode");
        $display("PASS tb_fpu");$finish;
    end
endmodule
