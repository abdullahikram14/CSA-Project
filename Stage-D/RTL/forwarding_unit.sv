module forwarding_unit(input wire [4:0] src,input wire [31:0] original,
    input wire mw,ww,input wire [4:0] md,wd,input wire [31:0] mv,wv,output wire [31:0] value);
    assign value = src==0 ? 0 : (mw&&md==src) ? mv : (ww&&wd==src) ? wv : original;
endmodule
