module imm_generator(input logic [31:0] instruction,output logic [31:0] ri);
    wire [31:0] i=instruction;
    always_comb case(i[6:0])
        7'h23,7'h27: ri={{20{i[31]}},i[31:25],i[11:7]};
        7'h63: ri={{19{i[31]}},i[31],i[7],i[30:25],i[11:8],1'b0};
        7'h17,7'h37: ri={i[31:12],12'b0};
        7'h6f: ri={{11{i[31]}},i[31],i[19:12],i[20],i[30:21],1'b0};
        default: ri={{20{i[31]}},i[31:20]};
    endcase
endmodule
