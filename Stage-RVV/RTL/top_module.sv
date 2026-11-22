module top_module #(parameter IMEM_FILE="InstrMemFile.mem",parameter integer IMEM_BYTES=1024,
    parameter integer DMEM_WORDS=32,parameter DUAL_ISSUE=1,parameter ENABLE_F=1)(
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
    wire x0_advance;
    // EXTENSION DECLARATIONS
    // EXTENSION DECODE
    // EXTENSION EXECUTE
    wire ext_base_claim,ext_base_wait,ext_base_trap,ext_base_write,ext_base_load,ext_base_store;
    wire [31:0] ext_base_result,ext_base_addr,ext_base_store_data;
    rv_extension_lane #(.ENABLE_F(ENABLE_F)) extension(
        clk,rst,x0_valid,x0_advance,x0_insn,x0_a,x0_b,
        retire_valid[0] && !retire_trap[0],w0_insn,w0_value,
        ext_base_claim,ext_base_wait,ext_base_trap,ext_base_write,
        ext_base_load,ext_base_store,ext_base_result,ext_base_addr,ext_base_store_data);
    
    wire ai_ok, ai_wb_ok, ai_wb_we; wire [1:0] ai_op;
    wire [31:0] ai_value,ai_acc;
    ai_decoder decode_ai(x0_insn,ai_ok,ai_op,);
    ai_decoder commit_ai(w0_insn,ai_wb_ok,,ai_wb_we);
    ai_execution_unit ai(ai_op,x0_a,x0_b,ai_acc,ai_value);
    ai_accumulator accumulator(clk,rst,retire_valid[0]&&!retire_trap[0]&&ai_wb_ok&&ai_wb_we,w0_value,ai_acc);
    wire vector_claim, vector_wait, vector_fault, vector_write_int;
    wire [3:0] vector_cause;
    wire [31:0] vector_value, vector_address, vector_store_data;
    wire vector_preview, vector_request, vector_store;
    wire [2:0] vector_size;
    wire [31:0] memory_port_data;
    wire memory_port_fault;
    vector_lane vectors(.clk(clk), .rst(rst), .valid(x0_valid && !x0.f.bad && !x0.f.fault),
        .advance(x0_advance && !x0.f.bad && !x0.f.fault), .retire(retire_valid[0]),
        .retire_fault(retire_trap[0]), .insn(x0_insn), .rs1(x0_a), .rs2(x0_b),
        .claimed(vector_claim), .waiting(vector_wait), .fault(vector_fault),
        .writes_integer(vector_write_int), .fault_cause(vector_cause), .value(vector_value),
        .preview(vector_preview), .mem_request(vector_request), .mem_write(vector_store),
        .mem_address(vector_address), .mem_data(vector_store_data), .mem_size(vector_size),
        .mem_read_data(memory_port_data), .mem_fault(memory_port_fault));

    // CUSTOM EXTENSION MUX BEGIN
    assign ext_claim=vector_claim ? 1'b1 : (ai_ok ? 1'b1 : (ext_base_claim));
    assign ext_wait=vector_claim ? vector_wait : (ai_ok ? 0 : (ext_base_wait));
    assign ext_trap=vector_claim ? vector_fault : (ai_ok ? 0 : (ext_base_trap));
    assign ext_write=vector_claim ? vector_write_int : (ai_ok ? 1'b1 : (ext_base_write));
    assign ext_load=vector_claim ? 0 : (ai_ok ? 0 : (ext_base_load));
    assign ext_store=vector_claim ? 0 : (ai_ok ? 0 : (ext_base_store));
    assign ext_result=vector_claim ? vector_value : (ai_ok ? ai_value : (ext_base_result));
    assign ext_addr=vector_claim ? 0 : (ai_ok ? 0 : (ext_base_addr));
    assign ext_store_data=vector_claim ? 0 : (ai_ok ? 0 : (ext_base_store_data));
    // CUSTOM EXTENSION MUX END
    // END EXTENSION EXECUTE

    // DATA MEMORY
    wire port_load=vector_request ? !vector_store : m0_load;
    wire port_store=vector_request ? vector_store : m0_store;
    wire [31:0] port_address=vector_request ? vector_address : m0_addr;
    wire [31:0] port_store_data=vector_request ? vector_store_data : m0_store_data;
    wire [2:0] port_size=vector_request ? vector_size : m0_f3;
    assign m0_read_data=memory_port_data;
    assign m0_mem_fault=!vector_request && memory_port_fault;

    data_memory #(.depth(DMEM_WORDS)) u_datamem(.clk(clk),.rst(rst),.MemRead(port_load),.MemWrite(port_store),
        .f3(port_size),.addr(port_address),.dataW(port_store_data),.dataR(memory_port_data),.fault(memory_port_fault));
    // END DATA MEMORY

    wire [63:0] window; wire [3:0] half_ok;
    wire [31:0] raw0,raw1,insn0,insn1;wire [2:0] len0,len1;wire bad0,bad1,fault0,fault1;
    fetch_unit #(IMEM_FILE,IMEM_BYTES) u_imem(pc_fetch,window,half_ok);
    dual_decompress #(ENABLE_F) decompress(window,half_ok,raw0,raw1,insn0,insn1,len0,len1,bad0,bad1,fault0,fault1);
    always @* begin fi0={pc_fetch,raw0,insn0,len0,bad0,fault0};
        fi1={pc_fetch+len0,raw1,insn1,len1,bad1,fault1};end
    wire refill;wire accept_fetch=refill&&!stopped&&!flush;
    fetch_queue #($bits(fetch_t)) id(clk,rst,flush,issued,accept_fetch,2'd2,fi0,fi1,dcount,d0,d1,refill);
    pc_control u_pc(clk,rst,flush,accept_fetch,redirect_target,len0,len1,1'b1,pc_fetch);
    RegesterFIle u_regfile(.clk(clk),.rst(rst),.ra1(ra0),.ra2(rb0),.rd1(rf0a),.rd2(rf0b),
        .write_enable(retire_writes[0]),.wa(waddr[4:0]),.wr(w0.value),.ra3(ra1),.ra4(rb1),.rd3(rf1a),.rd4(rf1b),
        .write_enable1(retire_writes[1]),.wa1(waddr[9:5]),.wr1(w1.value));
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
    alu_lane0 lane0(x0_insn,x0_pc,x0_a,x0_b,x0.f.len,int0_value,int0_addr,int0_target,
        int0_we,int0_load,int0_store,int0_taken,int0_bad,int0_env);
    wire [31:0] int1_value;wire int1_we,int1_bad;
    alu_lane1 lane1(x1.f.insn,x1.f.pc,x1_a,x1_b,x1.f.len,int1_value,int1_we,int1_bad);
    wire [31:0] x0_mem_addr=ext_claim?ext_addr:int0_addr;
    wire x0_load=ext_claim?ext_load:int0_load,x0_store=ext_claim?ext_store:int0_store;
    wire x0_fault=x0.f.fault||x0.f.bad||(ext_claim?ext_trap:(int0_bad||int0_env));
    wire x1_fault=x1.f.fault||x1.f.bad||int1_bad;
    wire x0_redirect=x0_valid&&!ext_claim&&!x0_fault&&int0_taken;
    wire mem_exception=mv[0]&&m0_mem_fault;
    wire execute_wait=x0_valid&&ext_claim&&ext_wait&&!x0.f.bad&&!x0.f.fault;
    assign x0_advance=x0_valid&&!execute_wait&&!mem_exception;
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
        xm0.cause=x0.f.fault ? 4'd1 : x0.f.bad ? 4'd2 :
                  vector_claim ? vector_cause : (ext_claim || int0_bad) ? 4'd2 :
                  x0_insn[20] ? 4'd3 : 4'd11;
        xm1='0;xm1.f=x1.f;xm1.value=int1_value;xm1.wr=int1_we;xm1.fault=x1_fault;
        xm1.cause=x1.f.fault?4'd1:4'd2;
    end
    wire misaligned=((m0_f3[1:0]==1)&&m0_addr[0])||((m0_f3[1:0]==2)&&|m0_addr[1:0]);
    always @* begin
        mw0.f=m0.f;mw0.value=mvals[31:0];mw0.wr=m0.wr;mw0.fault=m0.fault||m0_mem_fault;mw0.serial_op=m0.serial_op;
        mw0.cause=m0.fault?m0.cause:m0.store?(misaligned?6:7):(misaligned?4:5);
        mw1.f=m1.f;mw1.value=m1.value;mw1.wr=m1.wr;mw1.fault=m1.fault;mw1.cause=m1.cause;mw1.serial_op=0;
    end
    wire [9:0] a_tags,b_tags,d_tags;wire [1:0] usa,usb,write_tag,simple,serial_tag;
    dual_decoder decoders(d0.insn,d1.insn,a_tags,b_tags,d_tags,usa,usb,write_tag,simple,serial_tag);
    assign d0_serial=serial_tag[0];assign d1_serial=serial_tag[1];
    wire raw_pair,waw_pair;
    dependency_checker dependencies(write_tag[0],write_tag[1],usa[1],usb[1],d_tags[4:0],d_tags[9:5],
        ra1,rb1,raw_pair,waw_pair);
    wire [31:0] busy_map,pending;
    scoreboard destinations({retire_writes,mwrites,xv[1]&&int1_we,xv[0]&&xm0.wr},
        {waddr,maddr,x1.f.insn[11:7],x0_insn[11:7]}, {5'b0,x0_load},busy_map,pending);
    wire head_raw=(usa[0]&&pending[ra0])||(usb[0]&&pending[rb0]);
    wire tail_raw=(usa[1]&&pending[ra1])||(usb[1]&&pending[rb1]);
    wire older_serial=(xv[0]&&x0.serial_op)||(mv[0]&&m0.serial_op)||(wv[0]&&w0.serial_op);
    assign hazard=older_serial || (dcount!=0 && (head_raw ||
        (d0_serial && (|xv || |mv || |wv))));
    wire control0=d0.insn[6:0]==7'h63||d0.insn[6:0]==7'h6f||d0.insn[6:0]==7'h67||d0.bad||d0.fault;
    issue_unit issue(DUAL_ISSUE!=0,dcount,hold_front||flush||stopped,tail_raw,control0,simple[1],
        d0_serial,raw_pair||waw_pair,issued);
    forward_pair xa(x0_insn[19:15],x0.a,mwrites,retire_writes,maddr,waddr,mvals,wvals,x0_a);
    forward_pair xb(x0_insn[24:20],x0.b,mwrites,retire_writes,maddr,waddr,mvals,wvals,x0_b);
    forward_pair ya(x1.f.insn[19:15],x1.a,mwrites,retire_writes,maddr,waddr,mvals,wvals,x1_a);
    forward_pair yb(x1.f.insn[24:20],x1.b,mwrites,retire_writes,maddr,waddr,mvals,wvals,x1_b);
    paired_register #($bits(execute_t),0) ex(clk,rst,hold_ex,bubble_ex,{issued==2,issued!=0},
        {dx1,dx0},xv,{x1,x0});
    paired_register #($bits(mem_t),1) mem(clk,rst,1'b0,mem_exception,
        {xv[1]&&!execute_wait&&!x0_fault&&!x0_redirect,x0_advance},{xm1,xm0},mv,{m1,m0});
    paired_register #($bits(wb_t),2) wb(clk,rst,1'b0,1'b0,
        {mv[1]&&!m0_mem_fault,mv[0]},{mw1,mw0},wv,{w1,w0});
    retire_unit commit(wv,{w1.fault,w0.fault},{w1.wr,w0.wr},waddr,retire_valid,retire_trap,retire_writes);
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
