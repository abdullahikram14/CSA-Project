module tb_vector_config;
    timeunit 1ns; timeprecision 1ps;
    reg clk=0,rst=1,write_enable=0;
    reg [31:0] insn,rs1=40,rs2=0,vtype=0;
    reg [4:0] vl=7,reg_index=0;
    reg [127:0] vector_in=128'hfedcba98;
    wire claimed,legal; wire [31:0] next_vtype; wire [4:0] next_vl;
    wire [127:0] source1,source2,old_dest,mask;
    always #5 clk=~clk;
    vector_config cfg(insn,rs1,rs2,vtype,vl,claimed,legal,next_vtype,next_vl);
    vector_register_file rf(clk,rst,write_enable,reg_index,5'd31,5'd1,reg_index,vector_in,
                            source1,source2,old_dest,mask);

    task verify(input [31:0] word, exp_type, input [4:0] exp_vl);
        insn=word; #1;
        if (!claimed || !legal || next_vtype!==exp_type || next_vl!==exp_vl)
            $fatal(1,"instruction %h gave vtype=%h vl=%d",word,next_vtype,next_vl);
    endtask

    initial begin
        verify({1'b0,11'h010,5'd2,3'b111,5'd1,7'h57},32'h10,5'd4);
        verify({2'b11,10'h008,5'd3,3'b111,5'd1,7'h57},32'h08,5'd3);
        rs2=32'hc0;
        verify({7'b1000000,5'd3,5'd2,3'b111,5'd1,7'h57},32'hc0,5'd16);
        verify({1'b0,11'h001,5'd2,3'b111,5'd1,7'h57},32'h80000000,5'd0);
        verify({1'b0,11'h0c0,5'd0,3'b111,5'd0,7'h57},32'hc0,5'd7);
        verify({1'b0,11'h010,5'd0,3'b111,5'd0,7'h57},32'h80000000,5'd0);
        @(negedge clk); rst=0; write_enable=1;
        @(negedge clk); if(mask!==vector_in || source1!==vector_in)$fatal(1,"v0 write lost");
        reg_index=31;
        @(negedge clk); write_enable=0;
        if(source2!==vector_in || old_dest!==0)$fatal(1,"vector register addressing");
        $display("PASS tb_vector_config"); $finish;
    end
endmodule
