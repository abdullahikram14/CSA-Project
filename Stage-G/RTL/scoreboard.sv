// Stage tags are the authoritative scoreboard. A flush clears the tagged
// producer, so no separate busy-bit RAM can retain stale reservations.
module scoreboard(input wire [5:0] valid_writes,input wire [29:0] rd,
    input wire [5:0] result_unavailable,output reg [31:0] busy,pending);
    integer i;
    always_comb begin
        busy=0;pending=0;
        for(i=0;i<6;i=i+1) if(valid_writes[i]&&rd[i*5+:5]!=0) begin
            busy[rd[i*5+:5]]=1;
            if(result_unavailable[i]) pending[rd[i*5+:5]]=1;
        end
    end
endmodule
