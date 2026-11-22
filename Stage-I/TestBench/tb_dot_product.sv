module tb_dot_product;
    reg [31:0] a,b; wire signed [31:0] dot;
    dot_product_unit uut(a,b,dot);
    initial begin
        a=32'h80808080;b=a;#1;if(dot!==32'sd65536)$fatal;
        b=32'h7f7f7f7f;#1;if(dot!==-32'sd65024)$fatal;
        a=32'h017f80ff;b=32'hfe01ff7f;#1;if(dot!==32'sd126)$fatal;
        $display("PASS tb_dot_product"); $finish;
    end
endmodule
