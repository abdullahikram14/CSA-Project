module fpu(
    input wire clk, rst, start,
    input wire [31:0] insn, a, b, c, int_src,
    input wire [2:0] frm,
    output wire claimed, illegal, writes_integer,
    output wire busy, done,
    output wire [31:0] result,
    output wire [4:0] flags
);
    wire [6:0] opcode=insn[6:0], funct7=insn[31:25];
    wire [4:0] rs2=insn[24:20];
    wire [2:0] f3=insn[14:12], rm=f3==7 ? frm : f3;
    wire fused = opcode==7'h43 || opcode==7'h47 || opcode==7'h4b || opcode==7'h4f;
    wire opfp = opcode==7'h53;
    assign claimed = opfp || fused;
    function automatic [9:0] classify(input [31:0] x);
        reg sign,exp_zero,exp_ones,mant_zero;
        begin
            sign=x[31];exp_zero=x[30:23]==0;exp_ones=&x[30:23];mant_zero=x[22:0]==0;
            classify=0;
            if(exp_ones && !mant_zero) classify[x[22] ? 9 : 8]=1;
            else if(exp_ones) classify[sign ? 0 : 7]=1;
            else if(exp_zero && mant_zero) classify[sign ? 3 : 4]=1;
            else if(exp_zero) classify[sign ? 2 : 5]=1;
            else classify[sign ? 1 : 6]=1;
        end
    endfunction
    wire [9:0] ca=classify(a), cb=classify(b);
    wire nan_a=|ca[9:8],nan_b=|cb[9:8];
    wire [32:0] ra,rb,rc,rbma,rcma;
    wire addsub=opfp && (funct7==0 || funct7==4);
    wire multiply=opfp && funct7==8;
    wire [31:0] bma=addsub ? 32'h3f800000 : b;
    // Multiplication adds a zero with the product's sign to preserve signed zero.
    wire [31:0] cma=addsub ? b : multiply ? {a[31]^b[31],31'd0} : c;
    fNToRecFN #(8,24) reca(a,ra), recb(b,rb), rec_cma(cma,rcma), rec_bma(bma,rbma);
    wire [1:0] maop=fused ? opcode[3:2] : {1'b0,addsub && funct7==4};
    wire [32:0] ma_rec, ds_rec, itof_rec;
    wire [4:0] ma_flags,ds_flags,itof_flags,cmp_flags;
    wire [31:0] ma_y,ds_y,itof_y,ftoi_y;
    mulAddRecFN #(8,24) ma(1'b1,maop,ra,rbma,rcma,rm,ma_rec,ma_flags);
    recFNToFN #(8,24) ma_out(ma_rec,ma_y),ds_out(ds_rec,ds_y),itof_out(itof_rec,itof_y);
    wire divsqrt=opfp && (funct7==7'h0c || funct7==7'h2c);
    reg div_pending;
    wire ds_ready,ds_valid;
    divSqrtRecFN_small #(8,24,0) ds(!rst,clk,1'b1,ds_ready,
        start && !div_pending && divsqrt && !illegal,funct7==7'h2c,ra,rb,rm,
        ds_valid,,ds_rec,ds_flags);
    iNToRecFN #(32,8,24) itof(1'b1,!rs2[0],int_src,rm,itof_rec,itof_flags);
    wire [2:0] iflags;
    recFNToIN #(8,24,32) ftoi(1'b1,ra,rm,!rs2[0],ftoi_y,iflags);
    wire lt,eqv,gt,unordered;
    compareRecFN #(8,24) cmp(ra,rb,opfp && funct7==7'h50 && f3!=2,
                              lt,eqv,gt,unordered,cmp_flags);
    reg bad, int_dest;
    reg [31:0] res;
    reg [4:0] exc;
    always @* begin
        bad=0;int_dest=0;res=0;exc=0;
        if (fused) begin
            bad=insn[26:25]!=0 || rm>4;res=ma_y;exc=ma_flags;
        end else if(opfp) begin
            case(funct7)
              0,4,8: begin bad=rm>4;res=ma_y;exc=ma_flags;end
              7'h0c,7'h2c: bad=rm>4 || (funct7==7'h2c && rs2!=0);
              7'h10: begin
                  bad=f3>2;
                  case(f3)
                    0:res={b[31],a[30:0]};
                    1:res={!b[31],a[30:0]};
                    default:res={a[31]^b[31],a[30:0]};
                  endcase
              end
              7'h14: begin
                  bad=f3>1;exc={ca[8]||cb[8],4'd0};
                  if(nan_a && nan_b) res=32'h7fc00000;
                  else if(nan_a) res=b;
                  else if(nan_b) res=a;
                  else if(eqv) res=f3[0] ? a&b : a|b;
                  else res=(lt ^ f3[0]) ? a : b;
              end
              7'h50: begin
                  bad=f3>2;int_dest=1;exc=cmp_flags;
                  res=f3==2 ? eqv : f3==1 ? lt : (lt || eqv);
              end
              7'h60: begin bad=rm>4||rs2>1;int_dest=1;res=ftoi_y;exc={|iflags[2:1],3'd0,iflags[0]};end
              7'h68: begin bad=rm>4||rs2>1;res=itof_y;exc=itof_flags;end
              7'h70: begin bad=f3>1||rs2!=0;int_dest=1;res=f3==1 ? {22'd0,ca} : a;end
              7'h78: begin bad=f3!=0||rs2!=0;res=int_src;end
              default:bad=1;
            endcase
        end else bad=1;
    end
    assign illegal=bad;
    assign writes_integer=int_dest;
    reg short_done;
    reg [31:0] short_y;
    reg [4:0] short_flags;
    always @(posedge clk) begin
        if(rst) begin div_pending<=0;short_done<=0;end
        else begin
            short_done<=0;
            if(ds_valid) div_pending<=0;
            if(start && !div_pending && claimed && !illegal) begin
                if(divsqrt) begin
                    if(ds_ready) div_pending<=1;
                end else begin
                    short_done<=1;short_y<=res;short_flags<=exc;
                end
            end
        end
    end
    assign busy=div_pending;
    assign done=short_done || ds_valid;
    assign result=ds_valid ? ds_y : short_y;
    assign flags=ds_valid ? ds_flags : short_flags;
endmodule
