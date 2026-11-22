module issue_unit(input wire dual_enable,input wire [1:0] available,
    input wire block_head,block_tail,control0,simple1,serial0,conflict,
    output wire [1:0] issued);
    assign issued=available==0||block_head ? 0 :
        dual_enable && available==2 && !block_tail && !control0 && simple1 && !serial0 && !conflict ? 2 : 1;
endmodule
