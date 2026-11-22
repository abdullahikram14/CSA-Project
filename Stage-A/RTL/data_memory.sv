module data_memory #(parameter int n=32, depth=32, f3len=3,
                     parameter INIT_FILE="datamem.mem")(
    input logic clk,rst,MemRead,MemWrite, input logic [f3len-1:0] f3,
    input logic [n-1:0] addr,dataW, output logic [n-1:0] dataR, output logic fault
);
    logic [31:0] data_mem [0:depth-1];
    logic [31:0] lane;
    wire [29:0] word_index=addr[31:2];
    wire [4:0] shift={addr[1:0],3'b000};
    initial if(INIT_FILE!="") $readmemb(INIT_FILE,data_mem);
    always_comb begin
        fault=0; dataR=0; lane=0;
        if(MemRead || MemWrite) begin
            fault=word_index>=depth || (f3[1:0]==1 && addr[0])
                  || (f3[1:0]==2 && addr[1:0]!=0)
                  || (MemWrite ? f3>2 : (f3==3 || f3>5));
            if(!fault && MemRead) begin
                lane=data_mem[word_index] >> shift;
                case(f3)
                    0: dataR={{24{lane[7]}},lane[7:0]};
                    1: dataR={{16{lane[15]}},lane[15:0]};
                    2: dataR=lane;
                    4: dataR={24'b0,lane[7:0]};
                    5: dataR={16'b0,lane[15:0]};
                    default: dataR=0;
                endcase
            end
        end
    end
    // Reset halts stores. Initialized RAM retains its contents across CPU resets.
    always_ff @(posedge clk)
        if(!rst && MemWrite && !fault) case(f3)
            0: data_mem[word_index][shift+:8] <= dataW[7:0];
            1: data_mem[word_index][shift+:16] <= dataW[15:0];
            2: data_mem[word_index] <= dataW;
            default: ;
        endcase
endmodule
