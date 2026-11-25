`timescale 1ns / 1ps

module tb_top_module;

    // Testbench signals
    logic clk;
    logic rst;

    // Instantiate the Top Module
    top_module uut (
        .clk(clk),
        .rst(rst)
    );

    // Clock Generation: 10ns period (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task automatic load_instruction(input int addr, input logic [31:0] instruction);
        uut.u_imem.rom[addr] = instruction[7:0];
        uut.u_imem.rom[addr+1] = instruction[15:8];
        uut.u_imem.rom[addr+2] = instruction[23:16];
        uut.u_imem.rom[addr+3] = instruction[31:24];
    endtask

    // Stimulus and Simulation Runtime
    initial begin
        // Apply reset
        rst = 1;
        #1;

        // Leave NOPs between dependent instructions and after the taken branch.
        for (int i = 0; i < 76; i = i + 4)
        begin
            load_instruction(i, 32'h00000013);
        end
        load_instruction(0,  32'hFFF00093); // addi x1, x0, -1
        load_instruction(4,  32'h00500113); // addi x2, x0, 5
        load_instruction(16, 32'h00100223); // sb x1, 4(x0)
        load_instruction(20, 32'h00404183); // lbu x3, 4(x0)
        load_instruction(24, 32'h40110233); // sub x4, x2, x1
        load_instruction(36, 32'h00118293); // addi x5, x3, 1
        load_instruction(40, 32'h00000863); // beq x0, x0, +16
        load_instruction(52, 32'h06300413); // addi x8, x0, 99 (skipped)
        load_instruction(56, 32'h00208333); // add x6, x1, x2
        load_instruction(60, 32'h00900013); // addi x0, x0, 9
        load_instruction(64, 32'h00202423); // sw x2, 8(x0)
        load_instruction(68, 32'h00802383); // lw x7, 8(x0)

        #9;
        // Release reset and start execution
        rst = 0;

        // Follow the first instruction through all four pipeline registers.
        @(posedge clk);
        #1;
        if (uut.instr !== 32'hFFF00093 || uut.ID_PC_plus_4_wire !== 32'd4)
        begin
            $fatal(1, "IF/ID did not capture the first instruction");
        end
        @(posedge clk);
        #1;
        if (uut.EX_rd_addr_wire !== 5'd1 || uut.alu_result_wire !== 32'hFFFFFFFF)
        begin
            $fatal(1, "ID/EX did not supply the first instruction to the ALU");
        end
        @(posedge clk);
        #1;
        if (uut.MEM_RegWrite !== 1'b1 || uut.MEM_rd_addr_wire !== 5'd1 ||
            uut.MEM_alu_result_wire !== 32'hFFFFFFFF)
        begin
            $fatal(1, "EX/MEM did not capture the first ALU result");
        end
        @(posedge clk);
        #1;
        if (uut.WB_RegWrite !== 1'b1 || uut.WB_rd_addr_wire !== 5'd1 ||
            uut.wb_data_wire !== 32'hFFFFFFFF || uut.u_regfile.reg_mem[1] !== 32'd0)
        begin
            $fatal(1, "MEM/WB did not stage the first result for writeback");
        end

        repeat (25) @(negedge clk);
        if (uut.u_regfile.reg_mem[0] !== 32'd0 || uut.u_regfile.reg_mem[1] !== 32'hFFFFFFFF ||
            uut.u_regfile.reg_mem[2] !== 32'd5 || uut.u_regfile.reg_mem[4] !== 32'd6)
        begin
            $fatal(1, "Arithmetic writeback or x0 check failed");
        end
        if (uut.u_datamem.data_mem[4] !== 32'd255 || uut.u_datamem.data_mem[8] !== 32'd5 ||
            uut.u_regfile.reg_mem[3] !== 32'd255 || uut.u_regfile.reg_mem[5] !== 32'd256 ||
            uut.u_regfile.reg_mem[7] !== 32'd5)
        begin
            $fatal(1, "Load/store or load writeback check failed");
        end
        if (uut.u_regfile.reg_mem[6] !== 32'd4 || uut.u_regfile.reg_mem[8] !== 32'd0)
        begin
            $fatal(1, "Taken branch did not redirect to the expected instruction");
        end

        $display("tb_top_module passed");
        $finish;
    end

endmodule
