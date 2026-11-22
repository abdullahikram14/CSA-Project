// All M/F/CSR operations issue alone after older instructions retire. This
// makes one outstanding FP transaction sufficient. Store pending CSR/flag
// side effects in MEM/WB alongside their owning instruction and apply only
// on an architecturally successful retirement.
module rv_extension_lane #(parameter ENABLE_F=1)(
    input wire clk,rst,valid,advance,input wire [31:0] insn,lhs,rhs,
    input wire commit,input wire [31:0] wb_insn,wb_value,
    output wire claimed,waiting,fault,writes_int,load,store,
    output wire [31:0] result,address,store_data
);
    wire m,wait_m;
    wire [31:0] m_result;
    m_extension_lane m_lane(clk,rst,valid,insn,lhs,rhs,m,wait_m,m_result);

    wire fp_op,fp_bad,fp_int,fp_busy,fp_done,ls,ls_bad,flw,fsw;
    wire csr,csr_bad,csr_we;
    wire [7:0] csr_next;
    wire [2:0] frm;
    wire [31:0] a,b,c,fp_result,csr_old;
    wire [4:0] flags;
    reg mem_fp_we,wb_fp_we,mem_csr_we,wb_csr_we,mem_accrue,wb_accrue;
    reg [4:0] mem_flags,wb_flags;
    reg [7:0] mem_csr,wb_csr;
    fp_register_file fregs(clk,commit && wb_fp_we,wb_insn[11:7],wb_value,
                           insn[19:15],insn[24:20],insn[31:27],a,b,c);
    fpu fp(clk,rst,valid && ENABLE_F && !fp_busy && !fp_done,
           insn,a,b,c,lhs,frm,fp_op,fp_bad,fp_int,fp_busy,fp_done,fp_result,flags);
    fp_load_store transfer(insn,lhs,b,ls,ls_bad,flw,fsw,address,store_data);
    csr_unit csr_file(clk,rst,insn,lhs,csr,csr_bad,csr_old,csr_we,csr_next,
                      commit && wb_csr_we,wb_csr,commit && wb_accrue,wb_flags,frm);
    always @(posedge clk) begin
        if(rst) begin
            mem_fp_we<=0;wb_fp_we<=0;mem_csr_we<=0;wb_csr_we<=0;
            mem_accrue<=0;wb_accrue<=0;mem_flags<=0;wb_flags<=0;mem_csr<=0;wb_csr<=0;
        end else begin
            mem_fp_we <= ENABLE_F && advance && ((fp_op && !fp_bad && !fp_int) || (flw && !ls_bad));
            mem_accrue <= ENABLE_F && advance && fp_op && !fp_bad;
            mem_csr_we <= ENABLE_F && advance && csr_we;
            mem_flags<=flags; mem_csr<=csr_next;
            wb_fp_we<=mem_fp_we; wb_accrue<=mem_accrue; wb_csr_we<=mem_csr_we;
            wb_flags<=mem_flags; wb_csr<=mem_csr;
        end
    end
    assign claimed=m || (ENABLE_F && (fp_op || ls || csr));
    assign waiting=wait_m || (ENABLE_F && fp_op && !fp_bad && !fp_done);
    // The memory stage handles misalignment and access-fault cause selection.
    assign fault=ENABLE_F && ((fp_op && fp_bad) || (ls && insn[14:12]!=2) || (csr && csr_bad));
    assign result=m ? m_result : csr ? csr_old : fp_result;
    assign writes_int=m || (ENABLE_F && ((fp_op && fp_int) || csr));
    assign load=ENABLE_F && flw;
    assign store=ENABLE_F && fsw;
endmodule
