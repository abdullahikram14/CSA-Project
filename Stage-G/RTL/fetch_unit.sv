module fetch_unit #(parameter IMEM_FILE="InstrMemFile.mem",parameter integer IMEM_BYTES=1024)(
    input wire [31:0] pc, output wire [63:0] window, output wire [3:0] half_ok);
    reg [7:0] rom [0:IMEM_BYTES-1];
    initial if(IMEM_FILE!="") $readmemb(IMEM_FILE,rom);
    genvar h;
    generate for(h=0;h<4;h=h+1) begin: bank
        // Check without wrapping a 32-bit address near the end of memory.
        wire [32:0] pos={1'b0,pc}+2*h;
        assign half_ok[h]=!pc[0] && pos+1<IMEM_BYTES;
        assign window[16*h+:16]=half_ok[h]?{rom[pos+1],rom[pos]}:16'd0;
    end endgenerate
endmodule
