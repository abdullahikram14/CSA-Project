module tb_int8_multiplier;
    reg [31:0] a,b; wire [63:0] p;
    int x,y,lane;
    int8_multiplier uut(a,b,p);
    initial begin
        for (x=-128;x<=127;x++) for(y=-128;y<=127;y++) begin
            a={4{x[7:0]}}; b={4{y[7:0]}}; #1;
            for(lane=0;lane<4;lane++) if ($signed(p[16*lane+:16]) !== x*y) $fatal(1,"signed byte product");
        end
        $display("PASS tb_int8_multiplier"); $finish;
    end
endmodule
