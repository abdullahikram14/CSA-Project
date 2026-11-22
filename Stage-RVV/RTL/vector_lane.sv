// One outstanding vector instruction. EX owns temporary state; ordinary
// register and CSR updates take effect only when the instruction retires.
module vector_lane(
    input wire clk, rst, valid, advance, retire, retire_fault,
    input wire [31:0] insn, rs1, rs2,
    output wire claimed, waiting, fault, writes_integer,
    output wire [3:0] fault_cause,
    output wire [31:0] value,
    output wire preview, mem_request, mem_write,
    output wire [31:0] mem_address, mem_data,
    output wire [2:0] mem_size,
    input wire [31:0] mem_read_data,
    input wire mem_fault
);
    reg [31:0] vtype;
    reg [4:0] vl;
    reg [6:0] vstart;
    reg [1:0] vxrm;
    reg vxsat;
    wire [127:0] vs1, vs2, vd, mask;
    reg pending, pending_vector, pending_config, pending_csr, pending_csr_write, pending_mem_fault;
    reg [4:0] pending_destination;
    reg [11:0] pending_csr_index;
    reg [31:0] pending_csr_value, pending_vtype;
    reg [4:0] pending_vl;
    reg [6:0] pending_index;
    reg [127:0] pending_data;
    wire commit = pending && retire && !rst;
    wire write_vector = commit && pending_vector && (!retire_fault || pending_mem_fault);

    vector_register_file vector_regs(clk,rst,write_vector,insn[19:15],insn[24:20],insn[11:7],
        pending_destination,pending_data,vs1,vs2,vd,mask);

    wire is_op = insn[6:0]==7'h57;
    wire [2:0] format = insn[14:12];
    wire store = insn[6:0]==7'h27;
    wire is_memory = (store || insn[6:0]==7'h07) &&
                     (format==0 || format==5 || format==6 || format==7);
    wire is_config, config_legal, arithmetic_legal;
    wire [31:0] next_vtype;
    wire [4:0] next_vl;
    wire [127:0] arithmetic_result, mem_result;
    wire [1:0] sew = vtype[4:3];
    wire [2:0] width_code = sew==0 ? 3'd0 : sew==1 ? 3'd5 : 3'd6;
    wire memory_legal = !vtype[31] && format==width_code && insn[31:26]==0 &&
                        insn[24:20]==0 && (store || insn[25] || insn[11:7]!=0);
    wire done, access_fault;
    wire [3:0] access_cause;
    wire [6:0] access_index;
    vector_config cfg(insn,rs1,rs2,vtype,vl,is_config,config_legal,next_vtype,next_vl);
    vector_integer arithmetic(insn,rs1,vtype,vl,vstart,vs1,vs2,vd,mask,
                              arithmetic_legal,arithmetic_result);
    vector_memory memory(clk,rst,valid&&is_memory,memory_legal,store,rs1,sew,vl,vstart,
        insn[25],vd,mask,preview,mem_request,mem_write,mem_address,mem_data,mem_size,
        mem_read_data,mem_fault,done,access_fault,access_cause,access_index,mem_result);

    wire [11:0] csr = insn[31:20];
    wire csr_choice = csr==12'h008 || csr==12'h009 || csr==12'h00a || csr==12'h00f ||
                      csr==12'hc20 || csr==12'hc21 || csr==12'hc22;
    wire is_csr = insn[6:0]==7'h73 && format!=0 && csr_choice;
    wire [1:0] csr_op = format[1:0];
    wire read_only = csr[11:10]==2'b11;
    wire csr_writes = csr_op==1 || insn[19:15]!=0;
    wire csr_bad = csr_op==0 || (read_only && csr_writes);
    wire [31:0] csr_source = format[2] ? {27'd0,insn[19:15]} : rs1;
    reg [31:0] csr_value;

    always @* case (csr)
        12'h008: csr_value={25'd0,vstart};
        12'h009: csr_value={31'd0,vxsat};
        12'h00a: csr_value={30'd0,vxrm};
        12'h00f: csr_value={29'd0,vxrm,vxsat};
        12'hc20: csr_value={27'd0,vl};
        12'hc21: csr_value=vtype;
        12'hc22: csr_value=32'd16;
        default: csr_value=0;
    endcase

    wire [31:0] next_csr = csr_op==1 ? csr_source :
                           csr_op==2 ? csr_value|csr_source : csr_value&~csr_source;
    assign claimed=is_op || is_memory || is_csr;
    assign waiting=is_memory && memory_legal && !done;
    assign fault=is_memory ? !memory_legal || (done && access_fault) :
                 is_config ? !config_legal : is_csr ? csr_bad : !arithmetic_legal;
    assign fault_cause=is_memory && memory_legal && done && access_fault ? access_cause : 4'd2;
    assign writes_integer=is_config || is_csr;
    assign value=is_csr ? csr_value : {27'd0,next_vl};

    always @(posedge clk) begin
        if (rst) begin
            vtype <= 32'h80000000;
            vl <= 0;
            vstart <= 0;
            vxrm <= 0;
            vxsat <= 0;
            pending <= 0;
        end else begin
            if (advance && claimed) begin
                pending <= 1;
                pending_vector <= (is_op && !is_config && !fault) ||
                                  (is_memory && memory_legal && !store);
                pending_config <= is_config && !fault;
                pending_csr <= is_csr;
                pending_csr_write <= is_csr && !fault && csr_writes;
                pending_csr_index <= csr;
                pending_csr_value <= next_csr;
                pending_mem_fault <= is_memory && memory_legal && done && access_fault;
                pending_index <= access_index;
                pending_destination <= insn[11:7];
                pending_vtype <= next_vtype;
                pending_vl <= next_vl;
                pending_data <= is_memory ? mem_result : arithmetic_result;
            end
            if (commit) begin
                pending <= 0;
                if (!retire_fault) begin
                    if (pending_config) begin
                        vtype <= pending_vtype;
                        vl <= pending_vl;
                    end
                    if (!pending_csr) vstart <= 0;
                    else if (pending_csr_write) case (pending_csr_index)
                        12'h008: vstart <= pending_csr_value[6:0];
                        12'h009: vxsat <= pending_csr_value[0];
                        12'h00a: vxrm <= pending_csr_value[1:0];
                        12'h00f: {vxrm,vxsat} <= pending_csr_value[2:0];
                        default: ;
                    endcase
                end else if (pending_mem_fault) vstart <= pending_index;
            end
        end
    end
endmodule
