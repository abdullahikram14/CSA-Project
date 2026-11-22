// Unit-stride vector memory with one scalar-port transaction per active lane.
// PROBE allows a synchronous scratchpad read to settle before TRANSFER.
module vector_memory(
    input wire clk, rst, valid, legal, store,
    input wire [31:0] base,
    input wire [1:0] sew,
    input wire [4:0] vl,
    input wire [6:0] vstart,
    input wire unmasked,
    input wire [127:0] source, mask,
    output wire preview, request, write_access,
    output wire [31:0] address, store_data,
    output wire [2:0] size,
    input wire [31:0] read_data,
    input wire memory_fault,
    output wire finished,
    output reg fault,
    output reg [3:0] cause,
    output reg [6:0] fault_index,
    output reg [127:0] result
);
    localparam IDLE=3'd0, SELECT=3'd1, PROBE=3'd2, TRANSFER=3'd3, COMPLETE=3'd4;
    reg [2:0] state;
    reg [6:0] index;
    wire [31:0] offset = {25'd0,index} << sew;
    wire active_lane = unmasked || mask[index];
    wire aligned = sew==0 || (sew==1 ? !address[0] : address[1:0]==0);

    assign address = base + offset;
    assign preview = valid && legal && state==PROBE && !store;
    assign request = valid && legal && state==TRANSFER;
    assign write_access = store;
    assign finished = state==COMPLETE;
    assign size = sew==2 ? 3'd2 : store ? {1'b0,sew} : (3'd4+{1'b0,sew});
    assign store_data = sew==0 ? {24'd0,source[index*8+:8]} :
                        sew==1 ? {16'd0,source[index*16+:16]} : source[index*32+:32];

    always @(posedge clk) begin
        if (rst || !valid || !legal) begin
            state <= IDLE;
            index <= 0;
            result <= 0;
            fault <= 0;
            fault_index <= 0;
            cause <= 0;
        end else case (state)
            IDLE: begin
                index <= vstart;
                result <= source;
                fault <= 0;
                fault_index <= 0;
                cause <= 0;
                state <= SELECT;
            end
            SELECT: begin
                if (index >= {2'd0,vl}) state <= COMPLETE;
                else if (!active_lane) index <= index+1'b1;
                else if (!aligned) begin
                    fault <= 1;
                    fault_index <= index;
                    cause <= store ? 4'd6 : 4'd4;
                    state <= COMPLETE;
                end else state <= PROBE;
            end
            PROBE: state <= TRANSFER;
            TRANSFER: begin
                if (memory_fault) begin
                    fault <= 1;
                    fault_index <= index;
                    cause <= store ? 4'd7 : 4'd5;
                    state <= COMPLETE;
                end else begin
                    if (!store) case (sew)
                        0: result[8*index+:8] <= read_data[7:0];
                        1: result[16*index+:16] <= read_data[15:0];
                        2: result[32*index+:32] <= read_data;
                        default: ;
                    endcase
                    index <= index+1'b1;
                    state <= SELECT;
                end
            end
            COMPLETE: ;
            default: state <= IDLE;
        endcase
    end
endmodule
