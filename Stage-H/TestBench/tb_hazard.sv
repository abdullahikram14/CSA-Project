module tb_hazard; reg v,a,b;reg [4:0] rd,ra,rb;wire h;
hazard_unit u(v,rd,a,b,ra,rb,h);
integer i;initial begin for (i=0;i<256;i=i+1) begin
    {v,a,b,rd[1:0],ra[1:0],rb[0]}=i;rd[4:2]=0;ra[4:2]=0;rb[4:1]=0;#1;
    if(h!==(v&&rd!=0&&((a&&ra==rd)||(b&&rb==rd)))) $fatal(1,"load interlock");
end $display("PASS tb_hazard");$finish;end endmodule
