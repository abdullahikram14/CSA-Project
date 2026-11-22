`timescale 1ns/1ps
module tb_top_module;
    logic clk=0, rst=1; always #5 clk=~clk;
    wire [1:0] valid, fault, writes; wire[9:0] rd; wire[63:0] pc,val;
    wire trap;wire [31:0] cause;
    top_module #(.IMEM_FILE("rv32i.mem"),.IMEM_BYTES(256)) dut(
        .clk(clk),.rst(rst),.trap(trap),.trap_cause(cause),.retire_valid(valid),
        .retire_trap(fault),.retire_writes(writes),.retire_pc(pc),.retire_value(val),.retire_rd(rd));
    integer count=0;
    task automatic check(input integer lane, input integer p,r, input logic [31:0] expected);
        begin
            if(pc[lane*32+:32]!==p || fault[lane]!==0 || writes[lane] !== (r!=0))
                $fatal(1,"bad retirement %0d PC=%h expected PC=%h",count,pc[lane*32+:32],p);
            if(r!=0 && (rd[lane*5+:5]!==r || val[lane*32+:32]!==expected))
                $fatal(1,"PC %h write x%0d=%h expected x%0d=%h",p,rd[lane*5+:5],val[lane*32+:32],r,expected);
        end
    endtask
    initial begin
        repeat(3) @(negedge clk);rst=0;
        repeat(320) begin @(posedge clk);
            for(int i=0;i<2;i++) if(valid[i])begin
                case(count)
                    0: check(i,0,1,32'hfffffff0); // addi x1,x0,-16
                    1: check(i,4,2,32'h00000003); // addi x2,x0,3
                    2: check(i,8,3,32'hfffffff3); // add
                    3: check(i,12,3,32'hffffffed); // sub
                    4: check(i,16,3,32'hffffff80); // sll
                    5: check(i,20,3,32'h00000001); // slt
                    6: check(i,24,3,32'h00000000); // sltu
                    7: check(i,28,3,32'hfffffff3); // xor
                    8: check(i,32,3,32'h1ffffffe); // srl
                    9: check(i,36,3,32'hfffffffe); // sra
                    10: check(i,40,3,32'hfffffff3); // or
                    11: check(i,44,3,32'h00000000); // and
                    12: check(i,48,3,32'hffffffc0); // slli
                    13: check(i,52,3,32'h00000001); // slti
                    14: check(i,56,3,32'h00000000); // sltiu
                    15: check(i,60,3,32'h0000000f); // xori
                    16: check(i,64,3,32'h3ffffffc); // srli
                    17: check(i,68,3,32'hfffffffc); // srai
                    18: check(i,72,3,32'hfffffff3); // ori
                    19: check(i,76,3,32'h00000000); // andi
                    20: check(i,80,4,32'habcde000); // lui
                    21: check(i,84,5,32'h00001054); // auipc
                    22: check(i,88,0,32'h00000000); // sw
                    23: check(i,92,6,32'hfffffff0); // lw
                    24: check(i,96,6,32'hffffffff); // lb
                    25: check(i,100,6,32'h000000ff); // lbu
                    26: check(i,104,6,32'hfffffff0); // lh
                    27: check(i,108,6,32'h0000fff0); // lhu
                    28: check(i,112,0,32'h00000000); // sb
                    29: check(i,116,0,32'h00000000); // sh
                    30: check(i,120,6,32'h03ff0003); // lw after partial stores
                    31: check(i,124,0,32'h00000000); // beq
                    32: check(i,132,0,32'h00000000); // beq fall-through
                    33: check(i,136,7,32'h00000001); // increment path signature
                    34: check(i,140,0,32'h00000000); // bne
                    35: check(i,148,0,32'h00000000); // bne fall-through
                    36: check(i,152,7,32'h00000002); // increment path signature
                    37: check(i,156,0,32'h00000000); // blt
                    38: check(i,164,0,32'h00000000); // blt fall-through
                    39: check(i,168,7,32'h00000003); // increment path signature
                    40: check(i,172,0,32'h00000000); // bge
                    41: check(i,180,0,32'h00000000); // bge fall-through
                    42: check(i,184,7,32'h00000004); // increment path signature
                    43: check(i,188,0,32'h00000000); // bltu
                    44: check(i,196,0,32'h00000000); // bltu fall-through
                    45: check(i,200,7,32'h00000005); // increment path signature
                    46: check(i,204,0,32'h00000000); // bgeu
                    47: check(i,212,0,32'h00000000); // bgeu fall-through
                    48: check(i,216,7,32'h00000006); // increment path signature
                    49: check(i,220,8,32'h000000e0); // jal
                    50: check(i,228,9,32'h000000f1); // odd jump target
                    51: check(i,232,10,32'h000000ec); // jalr
                    52: check(i,240,0,32'h00000000); // fence
                    53: begin
                        if(fault[i]!==1 || writes[i]!==0 || pc[i*32+:32]!==244) $fatal(1,"ECALL");
                        @(negedge clk);if(trap!==1 || cause!==11)$fatal(1,"cause");
                        $display("PASS tb_top_module: 53 architectural steps and ECALL");$finish;
                    end
                    default: $fatal(1,"extra retire");
                endcase
                count++;
            end
        end
        $fatal(1,"timeout after %0d retirements",count);
    end
endmodule
