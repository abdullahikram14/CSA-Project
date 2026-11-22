module RegesterFIle #(parameter int address=5,n=32,depth=32)(
    input logic clk,rst, input logic [address-1:0] ra1,ra2,
    input logic write_enable, input logic [address-1:0] wa, input logic [n-1:0] wr,
    output logic [n-1:0] rd1,rd2
);
    logic [n-1:0] reg_mem [0:depth-1];
    assign rd1=(ra1==0) ? '0 : reg_mem[ra1];
    assign rd2=(ra2==0) ? '0 : reg_mem[ra2];
    always_ff @(posedge clk) begin
        if(rst)
            for(int i=0;i<depth;i++) reg_mem[i]<='0;
        else if(write_enable && wa!=0) reg_mem[wa]<=wr;
    end
endmodule
