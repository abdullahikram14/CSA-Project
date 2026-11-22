module hazard_unit(input wire load_valid,input wire [4:0] load_rd,
    input wire uses_a,uses_b,input wire [4:0] ra,rb,output wire stall);
    assign stall = load_valid && load_rd!=0 &&
        ((uses_a && load_rd==ra) || (uses_b && load_rd==rb));
endmodule
