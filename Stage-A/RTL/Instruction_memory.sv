module Instruction_memory #(parameter IMEM_FILE="InstrMemFile.mem",parameter int depth=1024)(
    input logic [31:0] pc,output logic [31:0] instruction, output logic fetch_fault
);
    logic [7:0] rom [0:depth-1];
    initial if(IMEM_FILE!="") $readmemb(IMEM_FILE,rom);
    always_comb begin
        instruction=0; fetch_fault=1;
        if(pc[1:0]==0 && pc<=depth-4) begin
            instruction={rom[pc+3],rom[pc+2],rom[pc+1],rom[pc]}; fetch_fault=0;
        end
    end
endmodule
