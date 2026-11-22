module tb_half_fetch;
    timeunit 1ns; timeprecision 1ps;
    logic [31:0] pc,ins; logic fault;
    Instruction_memory #(.IMEM_FILE(""),.depth(8)) uut(pc,ins,fault);
    task probe(input logic [31:0] at,expected);
        pc=at;#1;if(fault!==0 || ins!==expected) $fatal(1,"pc=%h got=%h",pc,ins);
    endtask
    initial begin
        {uut.rom[1],uut.rom[0]}=16'h4505;
        {uut.rom[5],uut.rom[4],uut.rom[3],uut.rom[2]}=32'hfff58593;
        {uut.rom[7],uut.rom[6]}=16'h8082;
        probe(0,'h4505);probe(2,'hfff58593);probe(6,'h8082);
        uut.rom[6]=8'h13;#1;if(fault!==1) $fatal;
        pc=1;#1;if(fault!==1) $fatal;
        pc=32'hfffffffe;#1;if(fault!==1) $fatal;
        $display("PASS tb_half_fetch");$finish;
    end
endmodule
