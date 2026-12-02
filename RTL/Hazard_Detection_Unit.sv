`timescale 1ps/1ps
module Hazard_Detection_Unit#(
    parameter int ADDRESS = 5
)(
    input logic [ADDRESS-1:0] EX_rd_out,
    input logic [ADDRESS-1:0] ID_rs1_out,
    input logic [ADDRESS-1:0] ID_rs2_out,
    input logic EX_memRead_out,
    
    output logic IF_ID_writeOut,
    output logic PC_write,
    output logic stallSel
);
always_comb 
begin
    PC_write = 1;
    IF_ID_writeOut = 1;
    stallSel =0 ;
    if(EX_memRead_out == 1)
    begin
        if(EX_rd_out == ID_rs1_out || EX_rd_out == ID_rs2_out)
        begin
            PC_write = 0;
            IF_ID_writeOut = 0;
            stallSel = 1;
        end
        else
        begin
            PC_write = 1;
            IF_ID_writeOut = 1;
            stallSel =0 ;
        end
    end
    else
    begin
        PC_write = 1;
        IF_ID_writeOut = 1;
        stallSel =0 ;
    end
            
end

endmodule