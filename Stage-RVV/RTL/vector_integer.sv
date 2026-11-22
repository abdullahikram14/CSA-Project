// Element-local operations in the supported RVV instruction subset.
// Retain old masked/tail elements for both the undisturbed and agnostic
// policies. The specification permits retaining agnostic elements.
module vector_integer(
    input wire [31:0] insn, scalar, vtype,
    input wire [4:0] vl,
    input wire [6:0] vstart,
    input wire [127:0] vs1, vs2, vd, mask,
    output reg legal,
    output reg [127:0] result
);
    localparam VADD=6'h00, VSUB=6'h02, VRSUB=6'h03, VAND=6'h09,
               VOR=6'h0a, VXOR=6'h0b, VMERGE=6'h17, VSHIFT=6'h25,
               VSRL=6'h28, VSRA=6'h29;
    wire [5:0] op = insn[31:26];
    wire [2:0] format = insn[14:12];
    wire unmasked = insn[25];
    wire immediate = format==3'b011;
    wire ivv = format==3'b000;
    wire ivx = format==3'b100;
    wire mvv = format==3'b010;
    wire mvx = format==3'b110;
    wire from_vector = ivv || mvv;
    wire multiply = (mvv || mvx) && op==VSHIFT;
    wire [31:0] immediate_value = {{27{insn[19]}},insn[19:15]};
    reg [31:0] element1, element2, lane_result;
    reg [7:0] lhs_byte, rhs_byte;
    reg [15:0] lhs_half, rhs_half;
    reg [4:0] shift_count;
    reg signed [31:0] signed_lhs;
    integer i;

    always @* begin
        result = vd;
        legal = 0;
        element1 = 0;
        element2 = 0;
        lane_result = 0;
        lhs_byte=0; rhs_byte=0; lhs_half=0; rhs_half=0;
        shift_count=0; signed_lhs=0;
        if (!vtype[31] && vtype[5:3] <= 2 && vtype[2:0] == 0 &&
            (unmasked || insn[11:7] != 0)) begin
            if (multiply) legal=1;
            else if (ivv || ivx || immediate) begin
                case (op)
                    VADD,VAND,VOR,VXOR,VSHIFT,VSRL,VSRA: legal=1;
                    VSUB: legal=!immediate;
                    VRSUB: legal=!ivv;
                    VMERGE: legal=!unmasked || insn[24:20]==0;
                    default: legal=0;
                endcase
            end
        end

        for (i=0; i<16; i=i+1) begin
            if (legal && i >= vstart && i < vl &&
                (unmasked || mask[i] || op==VMERGE)) begin
                case (vtype[5:3])
                    0: begin
                        lhs_byte=vs2[8*i+:8]; rhs_byte=vs1[8*i+:8];
                        element2={24'd0,lhs_byte};
                        element1=from_vector ? {24'd0,rhs_byte} : immediate ? immediate_value : scalar;
                        shift_count={2'd0,element1[2:0]};
                        signed_lhs={{24{lhs_byte[7]}},lhs_byte};
                    end
                    1: begin
                        lhs_half=vs2[16*i+:16]; rhs_half=vs1[16*i+:16];
                        element2={16'd0,lhs_half};
                        element1=from_vector ? {16'd0,rhs_half} : immediate ? immediate_value : scalar;
                        shift_count={1'b0,element1[3:0]};
                        signed_lhs={{16{lhs_half[15]}},lhs_half};
                    end
                    default: begin
                        element2=vs2[32*i+:32];
                        element1=from_vector ? vs1[32*i+:32] : immediate ? immediate_value : scalar;
                        shift_count=element1[4:0]; signed_lhs=element2;
                    end
                endcase

                if (multiply) lane_result=element2*element1;
                else case (op)
                    VADD: lane_result=element2+element1;
                    VSUB: lane_result=element2-element1;
                    VRSUB: lane_result=element1-element2;
                    VAND: lane_result=element2&element1;
                    VOR: lane_result=element2|element1;
                    VXOR: lane_result=element2^element1;
                    VMERGE: lane_result=(unmasked || mask[i]) ? element1 : element2;
                    VSHIFT: lane_result=element2<<shift_count;
                    VSRL: lane_result=element2>>shift_count;
                    VSRA: lane_result=signed_lhs>>>shift_count;
                    default: lane_result=0;
                endcase

                case (vtype[5:3])
                    0: result[i*8+:8]=lane_result[7:0];
                    1: result[i*16+:16]=lane_result[15:0];
                    default: result[i*32+:32]=lane_result;
                endcase
            end
        end
    end
endmodule
