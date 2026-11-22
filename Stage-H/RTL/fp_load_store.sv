module fp_load_store(
    input wire [31:0] insn, base, fs2,
    output wire claimed, illegal, load, store,
    output wire [31:0] address, store_data
);
    assign load=insn[6:0]==7'h07;
    assign store=insn[6:0]==7'h27;
    assign claimed=load||store;
    wire [11:0] imm=store ? {insn[31:25],insn[11:7]} : insn[31:20];
    assign address=base+{{20{imm[11]}},imm};
    assign store_data=fs2;
    // The processor traps misaligned transfers before asserting a memory enable.
    assign illegal=claimed && (insn[14:12]!=2 || address[1:0]!=0);
endmodule
