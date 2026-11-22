module RegesterFIle #(parameter int address=5,n=32,depth=32)(
    input logic clk,rst, input logic [address-1:0] ra1,ra2,
    input logic write_enable, input logic [address-1:0] wa, input logic [n-1:0] wr,
    output logic [n-1:0] rd1,rd2,
    input logic [address-1:0] ra3,ra4, input logic write_enable1,
    input logic [address-1:0] wa1,input logic [n-1:0] wr1,output logic [n-1:0] rd3,rd4);
    logic [n-1:0] reg_mem [0:depth-1];
    assign rd1=ra1==0?'0:reg_mem[ra1];
    assign rd2=ra2==0?'0:reg_mem[ra2];
    assign rd3=ra3==0?'0:reg_mem[ra3];
    assign rd4=ra4==0?'0:reg_mem[ra4];
    always_ff @(posedge clk) begin
        if(rst) for(int i=0;i<depth;i++) reg_mem[i]<='0;
        else begin
            if(write_enable && wa!=0) reg_mem[wa]<=wr;
            if(write_enable1 && wa1!=0) reg_mem[wa1]<=wr1;
        end
    end
endmodule
