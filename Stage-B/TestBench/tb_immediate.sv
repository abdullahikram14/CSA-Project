module tb_immediate;
    timeunit 1ns; timeprecision 1ps;
    logic [31:0] i,v; imm_generator dut(i,v);
    task check(input logic [31:0] bits,expected);
        i=bits;#1;if(v!==expected) $fatal(1,"i=%h v=%h wanted=%h",i,v,expected);
    endtask
    initial begin
        check('h80000013,-2048);check('h7ff00013,2047);
        check('hfe000fa3,-1);check('h80000063,-4096);check('h7e000fe3,4094);
        check('h8000006f,-1048576);check('h7ffff06f,1048574);check('habcde037,'habcde000);
        $display("PASS tb_immediate");$finish;
    end
endmodule
