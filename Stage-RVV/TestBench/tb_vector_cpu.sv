module tb_vector_cpu;
    timeunit 1ns; timeprecision 1ps;
    reg clk=0,rst=1;
    wire [1:0] trap;
    wire [31:0] cause[0:1];
    wire [31:0] signature[0:1][0:8];
    always #5 clk=~clk;

    for(genvar i=0;i<2;i=i+1) begin : widths
        top_module #(.IMEM_FILE("vector_program.mem"), .DUAL_ISSUE(i))
            cpu(.clk(clk),.rst(rst),.trap(trap[i]),.trap_cause(cause[i]));
        assign signature[i][0]=cpu.u_regfile.reg_mem[11];
        assign signature[i][1]=cpu.u_regfile.reg_mem[12];
        assign signature[i][2]=cpu.u_regfile.reg_mem[13];
        assign signature[i][3]=cpu.u_regfile.reg_mem[14];
        assign signature[i][4]=cpu.u_regfile.reg_mem[15];
        assign signature[i][5]=cpu.u_regfile.reg_mem[16];
        assign signature[i][6]=cpu.u_regfile.reg_mem[17];
        assign signature[i][7]=cpu.u_regfile.reg_mem[5];
        assign signature[i][8]=cpu.u_regfile.reg_mem[18];
    end

    initial begin
        repeat(3) @(negedge clk); rst=0;
        repeat(400) @(negedge clk);
        for(integer i=0;i<2;i=i+1) begin
            if(trap[i]!==1 || cause[i]!==2 ||
               signature[i][0]!==32'h80810002 || signature[i][1]!==4 ||
               signature[i][2]!==16 || signature[i][3]!==32'h7f80ff02 ||
               signature[i][4]!==0 || signature[i][5]!==1 ||
               signature[i][6]!==32'h80000000 || signature[i][7]!==0 ||
               signature[i][8]!==0)
                $fatal(1,"width=%d trap=%b cause=%h a1-a7=%h %h %h %h %h %h %h t0=%h s2=%h",
                    i+1,trap[i],cause[i],signature[i][0],signature[i][1],signature[i][2],
                    signature[i][3],signature[i][4],signature[i][5],signature[i][6],
                    signature[i][7],signature[i][8]);
        end
        $display("PASS tb_vector_cpu"); $finish;
    end
endmodule
