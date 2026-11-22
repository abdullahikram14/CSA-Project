module pc_control(input wire clk,rst,redirect,accept,input wire [31:0] target,
    input wire [2:0] len0,len1,input wire two,output reg [31:0] pc);
    always @(posedge clk) begin
        if(rst) pc<=0;
        else if(redirect) pc<=target;
        else if(accept) pc<=pc+len0+(two?len1:0);
    end
endmodule
