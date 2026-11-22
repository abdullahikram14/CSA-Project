// The second instruction has its own validity; one stall/flush applies to the bundle.
module paired_register #(parameter WIDTH=32,STAGE=0)(input wire clk,rst,hold,clear,
    input wire [1:0] vin,input wire [2*WIDTH-1:0] din,output wire [1:0] vout,
    output wire [2*WIDTH-1:0] dout);
    genvar k;
    generate for(k=0;k<2;k=k+1) begin: lane
        if(STAGE==0) ID_EX_Register #(.PAYLOAD_WIDTH(WIDTH)) p(.clk(clk),.rst(rst),.stall(hold),.flush(clear),
            .valid_in(vin[k]),.payload_in(din[k*WIDTH+:WIDTH]),.valid_out(vout[k]),.payload_out(dout[k*WIDTH+:WIDTH]));
        else if(STAGE==1) EX_MEM_Register #(.PAYLOAD_WIDTH(WIDTH)) p(.clk(clk),.rst(rst),.stall(hold),.flush(clear),
            .valid_in(vin[k]),.payload_in(din[k*WIDTH+:WIDTH]),.valid_out(vout[k]),.payload_out(dout[k*WIDTH+:WIDTH]));
        else MEM_WB_Register #(.PAYLOAD_WIDTH(WIDTH)) p(.clk(clk),.rst(rst),.stall(hold),.flush(clear),
            .valid_in(vin[k]),.payload_in(din[k*WIDTH+:WIDTH]),.valid_out(vout[k]),.payload_out(dout[k*WIDTH+:WIDTH]));
    end endgenerate
endmodule
