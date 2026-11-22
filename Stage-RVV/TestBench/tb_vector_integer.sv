module tb_vector_integer;
    timeunit 1ns; timeprecision 1ps;
    reg [31:0] insn,scalar=1,vtype=0;
    reg [4:0] vl=4; reg [6:0] vstart=1;
    reg [127:0] a=128'h04030201,b=128'hff807f01;
    reg [127:0] old=128'h112233445566778899aabbccddeeff00,mask=128'h6;
    wire legal; wire [127:0] result;
    vector_integer dut(insn,scalar,vtype,vl,vstart,a,b,old,mask,legal,result);
    initial begin
        insn={6'h00,1'b0,5'd2,5'd1,3'b000,5'd3,7'h57}; #1;
        if(!legal || result!=={old[127:32],32'hdd838100})
            $fatal(1,"masked vadd result %h",result);
        vstart=0; vtype=32'h10; vl=2; b=128'hffffffff80000000;
        insn={6'h29,1'b1,5'd2,5'd0,3'b100,5'd3,7'h57}; #1;
        if(!legal || result!=={old[127:64],64'hffffffffc0000000})$fatal(1,"vsra.vx");
        vtype=32'h80000000; #1; if(legal)$fatal(1,"vill accepted");
        $display("PASS tb_vector_integer");$finish;
    end
endmodule
