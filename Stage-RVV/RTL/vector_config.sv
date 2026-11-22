// RVV 1.0 vsetvli/vsetivli/vsetvl encodings. This stage supports LMUL=1,
// VLEN=128 and SEW of 8, 16 or 32. An unsupported type sets vill and vl=0.
module vector_config(
    input wire [31:0] insn, rs1_value, rs2_value, old_vtype,
    input wire [4:0] old_vl,
    output wire claimed, legal,
    output reg [31:0] next_vtype,
    output reg [4:0] next_vl
);
    wire vsetvli = !insn[31];
    wire vsetivli = insn[31:30] == 2'b11;
    wire vsetvl = insn[31:25] == 7'b1000000;
    wire rs1_is_zero = insn[19:15] == 0;
    wire rd_is_zero = insn[11:7] == 0;
    wire keep_vl = !vsetivli && rs1_is_zero && rd_is_zero;
    wire [31:0] proposed_type = vsetvl ? rs2_value :
        vsetivli ? {22'd0, insn[29:20]} : {21'd0, insn[30:20]};
    wire [4:0] vlmax = 5'd16 >> proposed_type[5:3];
    wire [31:0] avl = vsetivli ? {27'd0, insn[19:15]} :
        keep_vl ? {27'd0, old_vl} : rs1_is_zero ? 32'hffffffff : rs1_value;

    assign claimed = insn[6:0] == 7'h57 && insn[14:12] == 3'b111;
    assign legal = claimed && (vsetvli || vsetivli || vsetvl);
    wire supported_type = proposed_type[31:8] == 0 && proposed_type[2:0] == 0 &&
                          proposed_type[5:3] <= 2;
    wire reserved_keep = keep_vl && (old_vtype[31] || proposed_type[5:3] != old_vtype[5:3]);
    always @* begin
        next_vtype = 32'h80000000;
        next_vl = 0;
        if (legal && supported_type && !reserved_keep) begin
            next_vtype = proposed_type;
            next_vl = avl > {27'd0, vlmax} ? vlmax : avl[4:0];
        end
    end
endmodule
