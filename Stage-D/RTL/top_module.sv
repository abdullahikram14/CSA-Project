module top_module #(parameter IMEM_FILE="InstrMemFile.mem",parameter integer IMEM_BYTES=1024,
    parameter integer DMEM_WORDS=32,parameter DUAL_ISSUE=0,parameter ENABLE_F=0)(
    input wire clk,rst,output reg trap,output reg [31:0] trap_cause,
    output wire [1:0] retire_valid,retire_trap,retire_writes,
    output wire [63:0] retire_pc,retire_raw,retire_insn,retire_value,output wire [9:0] retire_rd);
    typedef struct packed {logic [31:0] pc,raw,insn; logic [2:0] len; logic bad,fault;} fetch_t;
    typedef struct packed {fetch_t f;logic [31:0] a,b;logic serial_op;} execute_t;
    typedef struct packed {fetch_t f;logic [31:0] value,addr,data;logic [2:0] f3;
        logic wr,load,store,fault,serial_op;logic [3:0] cause;} mem_t;
    typedef struct packed {fetch_t f;logic [31:0] value;logic wr,fault,serial_op;logic [3:0] cause;} wb_t;
    fetch_t d0,d1,fi0,fi1; execute_t x0,x1,dx0,dx1; mem_t m0,m1,xm0,xm1; wb_t w0,w1,mw0,mw1;
    wire [31:0] pc_fetch;
    reg [31:0] stop_pc;reg stopped;
    wire [31:0] pc_wire=stopped?stop_pc:pc_fetch;
    wire [1:0] dcount,issued,xv,mv,wv;
    wire flush,hold_front,hold_ex,bubble_ex;
    wire [31:0] redirect_target;
    wire [31:0] x0_insn=x0.f.insn,x0_pc=x0.f.pc,w0_insn=w0.f.insn,w0_pc=w0.f.pc,w0_value=w0.value;
    wire x0_valid=xv[0];
    wire [31:0] x0_a,x0_b,x1_a,x1_b;
    wire [31:0] m0_addr=m0.addr,m0_store_data=m0.data;
    wire [31:0] m0_read_data;
    wire [2:0] m0_f3=m0.f3;
    wire m0_valid=mv[0],m0_trap=m0.fault;
    wire m0_load=mv[0]&&m0.load&&!m0.fault;
    wire m0_store=mv[0]&&m0.store&&!m0.fault;
    wire m0_mem_fault;
    wire [31:0] wregs0=w0.f.insn,wregs1=w1.f.insn;
    wire [9:0] waddr={wregs1[11:7],wregs0[11:7]};
    wire [9:0] maddr={m1.f.insn[11:7],m0.f.insn[11:7]};
    wire [63:0] mvals={m1.value,m0.load?m0_read_data:m0.value};
    wire [1:0] mwrites={mv[1]&&m1.wr&&!m1.fault,mv[0]&&m0.wr&&!m0.fault&&!m0_mem_fault};
    wire [31:0] rf0a,rf0b,rf1a,rf1b;
    wire [4:0] ra0=d0.insn[19:15],rb0=d0.insn[24:20],ra1=d1.insn[19:15],rb1=d1.insn[24:20];
    wire ext_claim,ext_wait,ext_trap,ext_write,ext_load,ext_store;
    wire [31:0] ext_result,ext_addr,ext_store_data;
    // EXTENSION DECLARATIONS
    // EXTENSION DECODE
    // EXTENSION EXECUTE
    assign ext_claim=0;assign ext_wait=0;assign ext_trap=0;assign ext_write=0;
    assign ext_load=0;assign ext_store=0;assign ext_result=0;assign ext_addr=0;assign ext_store_data=0;
    // END EXTENSION EXECUTE

    // DATA MEMORY
    data_memory #(.depth(DMEM_WORDS)) u_datamem(.clk(clk),.rst(rst),.MemRead(m0_load),.MemWrite(m0_store),
        .f3(m0_f3),.addr(m0_addr),.dataW(m0_store_data),.dataR(m0_read_data),.fault(m0_mem_fault));
    // END DATA MEMORY

    wire [31:0] inst32,compressed,raw;wire bad,fault;
    Instruction_memory #(.IMEM_FILE(IMEM_FILE),.depth(IMEM_BYTES)) u_imem(.pc(pc_fetch),.instruction(raw),.fetch_fault(fault));
    compressed_decoder #(.ENABLE_F(ENABLE_F)) decompress(raw[15:0],compressed,bad);
    wire short_insn=raw[1:0]!=3;assign inst32=short_insn?compressed:raw;
    always @* begin fi0.pc=pc_fetch;fi0.raw=short_insn?{16'd0,raw[15:0]}:raw;fi0.insn=inst32;
        fi0.len=short_insn?2:4;fi0.bad=short_insn&&bad;fi0.fault=fault;end
    wire dv;
    IF_ID_Register #(.PAYLOAD_WIDTH($bits(fetch_t))) id(.clk(clk),.rst(rst),.stall(hold_front),.flush(flush),
        .valid_in(!stopped),.payload_in(fi0),.valid_out(dv),.payload_out(d0));
    assign dcount={1'b0,dv};assign d1='0;
    PC u_pc(clk,rst,flush?redirect_target:hold_front||stopped?pc_fetch:pc_fetch+fi0.len,pc_fetch);
    RegesterFIle u_regfile(.clk(clk),.rst(rst),.ra1(ra0),.ra2(rb0),.rd1(rf0a),.rd2(rf0b),
        .write_enable(retire_writes[0]),.wa(waddr[4:0]),.wr(w0.value));
    function automatic [31:0] wb_bypass(input [4:0] src,input [31:0] rv,
        input [1:0] we,input [9:0] rd,input [63:0] val);
        wb_bypass=src==0?0:we[1]&&rd[9:5]==src?val[63:32]:we[0]&&rd[4:0]==src?val[31:0]:rv;
    endfunction
    wire [63:0] wvals={w1.value,w0.value};
    wire d0_serial,d1_serial;
    always @* begin
        dx0={d0,wb_bypass(ra0,rf0a,retire_writes,waddr,wvals),wb_bypass(rb0,rf0b,retire_writes,waddr,wvals),d0_serial};
        dx1={d1,wb_bypass(ra1,rf1a,retire_writes,waddr,wvals),wb_bypass(rb1,rf1b,retire_writes,waddr,wvals),d1_serial};
    end
    wire [31:0] int0_value,int0_addr,int0_target;wire int0_we,int0_load,int0_store,int0_taken,int0_bad,int0_env;
    integer_execute lane0(x0_insn,x0_pc,x0_a,x0_b,x0.f.len,int0_value,int0_addr,int0_target,
        int0_we,int0_load,int0_store,int0_taken,int0_bad,int0_env);
    wire [31:0] int1_value;wire int1_we,int1_bad;
    assign int1_value=0;assign int1_we=0;assign int1_bad=0;
    wire [31:0] x0_mem_addr=ext_claim?ext_addr:int0_addr;
    wire x0_load=ext_claim?ext_load:int0_load,x0_store=ext_claim?ext_store:int0_store;
    wire x0_fault=x0.f.fault||x0.f.bad||(ext_claim?ext_trap:(int0_bad||int0_env));
    wire x1_fault=x1.f.fault||x1.f.bad||int1_bad;
    wire x0_redirect=x0_valid&&!ext_claim&&!x0_fault&&int0_taken;
    wire mem_exception=mv[0]&&m0_mem_fault;
    wire execute_wait=x0_valid&&ext_claim&&ext_wait&&!x0.f.bad&&!x0.f.fault;
    wire x0_advance=x0_valid&&!execute_wait&&!mem_exception;
    wire ex_exception=(x0_valid&&x0_fault)||(xv[1]&&x1_fault);
    wire stop_here=mem_exception || (!execute_wait&&ex_exception);
    wire [31:0] faulting_pc=mem_exception?m0.f.pc:x0_fault?x0_pc:x1.f.pc;
    assign redirect_target=stop_here?faulting_pc:int0_target;
    wire hazard;
    pipeline_control control(stop_here||x0_redirect,hazard,execute_wait,hold_front,hold_ex,bubble_ex,flush);
    always @(posedge clk) begin
        if(rst) begin stopped<=0;stop_pc<=0;end
        else if(stop_here) begin stopped<=1;stop_pc<=faulting_pc;end
    end
    always @* begin
        xm0.f=x0.f;xm0.value=ext_claim?ext_result:int0_value;xm0.addr=x0_mem_addr;
        xm0.data=ext_claim?ext_store_data:x0_b;xm0.f3=ext_claim?3'd2:x0_insn[14:12];
        xm0.wr=ext_claim?ext_write:int0_we;xm0.load=x0_load;xm0.store=x0_store;
        xm0.fault=x0_fault;xm0.serial_op=x0.serial_op;
        xm0.cause=x0.f.fault?4'd1:(x0.f.bad||ext_claim||int0_bad)?4'd2:x0_insn[20]?4'd3:4'd11;
        xm1='0;xm1.f=x1.f;xm1.value=int1_value;xm1.wr=int1_we;xm1.fault=x1_fault;
        xm1.cause=x1.f.fault?4'd1:4'd2;
    end
    wire misaligned=((m0_f3[1:0]==1)&&m0_addr[0])||((m0_f3[1:0]==2)&&|m0_addr[1:0]);
    always @* begin
        mw0.f=m0.f;mw0.value=mvals[31:0];mw0.wr=m0.wr;mw0.fault=m0.fault||m0_mem_fault;mw0.serial_op=m0.serial_op;
        mw0.cause=m0.fault?m0.cause:m0.store?(misaligned?6:7):(misaligned?4:5);
        mw1.f=m1.f;mw1.value=m1.value;mw1.wr=m1.wr;mw1.fault=m1.fault;mw1.cause=m1.cause;mw1.serial_op=0;
    end
    assign d0_serial=0;assign d1_serial=0;
    wire [6:0] op=d0.insn[6:0];
    wire uses_a=!(op==7'h17||op==7'h37||op==7'h6f||op==7'h0f);
    wire uses_b=op==7'h33||op==7'h23||op==7'h63;
    hazard_unit interlock(x0_valid&&x0_load,x0_insn[11:7],uses_a,uses_b,ra0,rb0,hazard);
    assign issued=(!hold_front && !flush && !stopped && dcount!=0)?1:0;
    assign rf1a=0;assign rf1b=0;assign x1_a=0;assign x1_b=0;
    forwarding_unit fwd_a(x0_insn[19:15],x0.a,mwrites[0],retire_writes[0],maddr[4:0],waddr[4:0],mvals[31:0],w0.value,x0_a);
    forwarding_unit fwd_b(x0_insn[24:20],x0.b,mwrites[0],retire_writes[0],maddr[4:0],waddr[4:0],mvals[31:0],w0.value,x0_b);
    ID_EX_Register #(.PAYLOAD_WIDTH($bits(execute_t))) ex(.clk(clk),.rst(rst),.stall(hold_ex),.flush(bubble_ex),
        .valid_in(issued!=0),.payload_in(dx0),.valid_out(xv[0]),.payload_out(x0));
    EX_MEM_Register #(.PAYLOAD_WIDTH($bits(mem_t))) mem(.clk(clk),.rst(rst),.stall(1'b0),.flush(mem_exception),
        .valid_in(x0_advance),.payload_in(xm0),.valid_out(mv[0]),.payload_out(m0));
    MEM_WB_Register #(.PAYLOAD_WIDTH($bits(wb_t))) wb(.clk(clk),.rst(rst),.stall(1'b0),.flush(1'b0),
        .valid_in(mv[0]),.payload_in(mw0),.valid_out(wv[0]),.payload_out(w0));
    assign x1='0;assign m1='0;assign w1='0;assign xv[1]=0;assign mv[1]=0;assign wv[1]=0;
    assign retire_valid=wv;assign retire_trap={1'b0,wv[0]&&w0.fault};
    assign retire_writes={1'b0,wv[0]&&!w0.fault&&w0.wr&&|waddr[4:0]};
    assign retire_pc={w1.f.pc,w0.f.pc};
    assign retire_raw={w1.f.raw,w0.f.raw};
    assign retire_insn={w1.f.insn,w0.f.insn};
    assign retire_value=wvals;
    assign retire_rd=waddr;
    always @(posedge clk) begin
        if(rst) begin trap<=0;trap_cause<=0;end
        else if(|retire_trap) begin trap<=1;trap_cause<=retire_trap[0]?w0.cause:w1.cause;end
    end
    // EXTENSION COMMIT
endmodule
