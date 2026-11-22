# Stage F · Asymmetric dual-issue execution

This snapshot follows [Stage E](../Stage-E/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

`DUAL_ISSUE=0` uses the same pipeline with one instruction admitted at a time. Dual mode allows a younger simple integer operation beside the older lane when dependencies and control permit. Slot 0 handles branch, jump, and load/store work. Slot 1 handles simple integer work.

EX, MEM, and WB carry two independently valid packets. Cross-lane forwarding selects the youngest available value. An older fault blocks the younger retirement and write. The verified issue-width example recorded 25 single-issue cycles, 17 dual-issue cycles, and eight paired retirements.

## RTL module files

This folder contains 31 RTL files. Relative to the previous snapshot, it adds 5 files, updates 1, and carries over 25. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`alu_lane0.sv`](RTL/alu_lane0.sv) | Runs the older integer instruction, including branch, jump, and load/store address generation. | Added. |
| [`alu_lane1.sv`](RTL/alu_lane1.sv) | Runs the younger simple integer operation. | Added. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Carried over. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`dependency_checker.sv`](RTL/dependency_checker.sv) | Checks within-pair read-after-write and write-after-write conflicts. | Carried over. |
| [`dual_decoder.sv`](RTL/dual_decoder.sv) | Extracts register tags and source-use, destination-write, simple-operation, and serialization flags for both slots. | Carried over. |
| [`dual_decompress.sv`](RTL/dual_decompress.sv) | Locates and expands two instructions in the fetch window, preserving their raw words, lengths, and validity. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`fetch_queue.sv`](RTL/fetch_queue.sv) | Buffers two instructions in program order and retains the younger entry after a single pop. | Carried over. |
| [`fetch_unit.sv`](RTL/fetch_unit.sv) | Provides an eight-byte instruction window and a valid bit for each halfword. | Carried over. |
| [`forward_pair.sv`](RTL/forward_pair.sv) | Selects an operand from either MEM or WB lane, prioritizing the youngest matching producer. | Added. |
| [`forwarding_unit.sv`](RTL/forwarding_unit.sv) | Selects a matching available producer over the sampled register value, with the newer candidate first. | Carried over. |
| [`hazard_unit.sv`](RTL/hazard_unit.sv) | Detects a load-use dependency on a nonzero integer destination in the single-issue pipeline. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Carried over. |
| [`integer_execute.sv`](RTL/integer_execute.sv) | Combines integer decode, immediate generation, and ALU execution into results, addresses, branch targets, and fault flags. | Carried over. |
| [`issue_unit.sv`](RTL/issue_unit.sv) | Admits zero, one, or two instructions according to operand availability, pair hazards, and lane restrictions. | Carried over. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Carried over. |
| [`paired_register.sv`](RTL/paired_register.sv) | Packages two independently valid instruction records into the selected EX, MEM, or WB register. | Added. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`pc_control.sv`](RTL/pc_control.sv) | Advances by accepted instruction lengths and prioritizes redirects. | Carried over. |
| [`pipeline_control.sv`](RTL/pipeline_control.sv) | Chooses a redirect flush, a load-use bubble, or a hold while a multicycle operation is busy. | Carried over. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Carried over. |
| [`retire_unit.sv`](RTL/retire_unit.sv) | Orders the two WB records and gates writes on validity, destination, and fault status. | Added. |
| [`scoreboard.sv`](RTL/scoreboard.sv) | Derives busy and pending integer destinations from live pipeline producers. | Carried over. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Instantiates dual decode, four register reads and two writes, pair dependency and availability logic, both ALU lanes, paired EX/MEM/WB registers, and gated two-lane retirement. |

## Testbenches

- **Added** [`tb_alu_lanes.sv`](TestBench/tb_alu_lanes.sv), [`tb_forward_pair.sv`](TestBench/tb_forward_pair.sv), [`tb_issue_width.sv`](TestBench/tb_issue_width.sv), [`tb_paired_regs.sv`](TestBench/tb_paired_regs.sv), [`tb_retire.sv`](TestBench/tb_retire.sv).
- **Carried over** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_compressed.sv`](TestBench/tb_compressed.sv), [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_dual_decode.sv`](TestBench/tb_dual_decode.sv), [`tb_dual_decompress.sv`](TestBench/tb_dual_decompress.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_fetch_queue.sv`](TestBench/tb_fetch_queue.sv), [`tb_fetch_window.sv`](TestBench/tb_fetch_window.sv), [`tb_forward.sv`](TestBench/tb_forward.sv), [`tb_four_port_reads.sv`](TestBench/tb_four_port_reads.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_hazard.sv`](TestBench/tb_hazard.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_issue.sv`](TestBench/tb_issue.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv), [`tb_pair_dependencies.sv`](TestBench/tb_pair_dependencies.sv), [`tb_pc_dual.sv`](TestBench/tb_pc_dual.sv), [`tb_pipeline_control.sv`](TestBench/tb_pipeline_control.sv), [`tb_pipeline_precise.sv`](TestBench/tb_pipeline_precise.sv), [`tb_pipeline_registers.sv`](TestBench/tb_pipeline_registers.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv), [`tb_scoreboard.sv`](TestBench/tb_scoreboard.sv), [`tb_top_module.sv`](TestBench/tb_top_module.sv).

## Memory images and program sources

| File | Purpose | Change |
|---|---|---|
| [`datamem.mem`](MEMFILES/datamem.mem) | Default word-oriented data RAM initialization. | Carried over |
| [`InstrMemFile.mem`](MEMFILES/InstrMemFile.mem) | Baseline instruction ROM image. | Carried over |
| [`mixed.mem`](MEMFILES/mixed.mem) | Assembled instruction bytes for the mixed-width program. | Carried over |
| [`mixed.S`](MEMFILES/mixed.S) | Source for the mixed-width RV32IC instruction image. | Carried over |
| [`regmem.mem`](MEMFILES/regmem.mem) | Baseline register initialization image retained in the folder. The Stage A and later integer register files initialize on reset. | Carried over |
| [`rv32i.mem`](MEMFILES/rv32i.mem) | RV32I instruction ROM used by the architectural sequence bench. | Carried over |

## Recorded Vivado checks

The entries below are the benches recorded for this stage's substeps. Carried-over source files are listed for reference. Use the proof for the exact test and source revision.

| Proof | Passing simulation tops |
|---|---|
| [`F01.txt`](Proof/F01.txt) | [`tb_alu_lanes`](TestBench/tb_alu_lanes.sv) |
| [`F02.txt`](Proof/F02.txt) | [`tb_paired_regs`](TestBench/tb_paired_regs.sv) |
| [`F03.txt`](Proof/F03.txt) | [`tb_forward_pair`](TestBench/tb_forward_pair.sv) |
| [`F04.txt`](Proof/F04.txt) | [`tb_retire`](TestBench/tb_retire.sv) |
| [`F05.txt`](Proof/F05.txt) | [`tb_issue_width`](TestBench/tb_issue_width.sv), [`tb_top_module`](TestBench/tb_top_module.sv), [`tb_pipeline_precise`](TestBench/tb_pipeline_precise.sv) |
