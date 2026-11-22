// Two elastic entries. A partial pop retains the younger instruction.
module fetch_queue #(parameter W=32)(input wire clk,rst,flush,
    input wire [1:0] pop_count, input wire push, input wire [1:0] push_count,
    input wire [W-1:0] in0,in1, output reg [1:0] count,
    output reg [W-1:0] head,tail,output wire can_refill);
    assign can_refill=(pop_count>=count);
    always @(posedge clk) begin
        if(rst||flush) begin count<=0;head<=0;tail<=0;end
        else if(can_refill) begin
            count<=push?push_count:2'd0;
            if(push) begin head<=in0;tail<=in1;end
        end else if(pop_count==1) begin head<=tail;count<=count-1'b1;end
    end
endmodule
