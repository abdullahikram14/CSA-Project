module forward_pair(input wire [4:0] src,input wire [31:0] original,
    input wire [1:0] mem_we,wb_we,input wire [9:0] mem_rd,wb_rd,
    input wire [63:0] mem_value,wb_value,output wire [31:0] value);
    // Lane 1 is younger within each stage. MEM overrides WB.
    wire [31:0] wb,m;
    forwarding_unit wb_priority(src,original,wb_we[1],wb_we[0],wb_rd[9:5],wb_rd[4:0],wb_value[63:32],wb_value[31:0],wb);
    forwarding_unit mem_priority(src,wb,mem_we[1],mem_we[0],mem_rd[9:5],mem_rd[4:0],mem_value[63:32],mem_value[31:0],m);
    assign value=m;
endmodule
