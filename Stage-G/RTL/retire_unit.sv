module retire_unit(input wire [1:0] valid,fault,writes,input wire [9:0] dest,
    output wire [1:0] retire,trap,write_en);
    assign retire={valid[1]&&valid[0]&&!fault[0],valid[0]};
    assign trap=retire&fault;
    assign write_en=retire&~fault&writes&{|dest[9:5],|dest[4:0]};
endmodule
