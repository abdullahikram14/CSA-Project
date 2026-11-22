module csr_unit(
    input wire clk,rst,
    input wire [31:0] insn,int_src,
    output wire claimed,illegal,
    output wire [31:0] read_data,
    output wire write_enable,
    output wire [7:0] next_fcsr,
    input wire commit_write,
    input wire [7:0] commit_value,
    input wire accrue,
    input wire [4:0] fp_flags,
    output wire [2:0] frm
);
    reg [7:0] fcsr;
    wire [11:0] addr=insn[31:20];
    wire [2:0] f3=insn[14:12];
    wire immediate=f3[2];
    wire [31:0] operand=immediate ? {27'b0,insn[19:15]} : int_src;
    assign claimed=insn[6:0]==7'h73 && f3[1:0]!=0;
    assign illegal=claimed && !(addr==1 || addr==2 || addr==3);
    assign frm=fcsr[7:5];
    assign read_data=addr==1 ? {27'b0,fcsr[4:0]} : addr==2 ? {29'b0,frm} : {24'b0,fcsr};
    assign write_enable=claimed && !illegal && (f3[1:0]==1 || insn[19:15]!=0);
    wire [7:0] field_value=f3[1:0]==1 ? operand[7:0] :
        f3[1:0]==2 ? read_data[7:0]|operand[7:0] : read_data[7:0]&~operand[7:0];
    assign next_fcsr=addr==1 ? {frm,field_value[4:0]} :
                     addr==2 ? {field_value[2:0],fcsr[4:0]} : field_value;
    always @(posedge clk) begin
        if(rst) fcsr<=0;
        else if(commit_write) fcsr<=commit_value;
        else if(accrue) fcsr[4:0]<=fcsr[4:0]|fp_flags;
    end
endmodule
