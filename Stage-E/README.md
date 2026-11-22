# Stage E · Pair admission and register ports

This snapshot follows [Stage D](../Stage-D/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

Stage E supplies the units needed to decide whether the next pair can issue together. The two source sets and destination tags let the scheduler check intra-pair RAW/WAW hazards. The scoreboard distinguishes an occupied destination from an unavailable result.

The top-level wiring is identical to Stage D. The new units are exercised independently here. Stage F connects the second issue, execution, and retirement path.

## RTL module files

This folder contains 26 RTL files. Relative to the previous snapshot, it adds 4 files, updates 1, and carries over 21. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Carried over. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`dependency_checker.sv`](RTL/dependency_checker.sv) | Checks within-pair read-after-write and write-after-write conflicts. | Added. |
| [`dual_decoder.sv`](RTL/dual_decoder.sv) | Extracts register tags and source-use, destination-write, simple-operation, and serialization flags for both slots. | Added. |
| [`dual_decompress.sv`](RTL/dual_decompress.sv) | Locates and expands two instructions in the fetch window, preserving their raw words, lengths, and validity. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`fetch_queue.sv`](RTL/fetch_queue.sv) | Buffers two instructions in program order and retains the younger entry after a single pop. | Carried over. |
| [`fetch_unit.sv`](RTL/fetch_unit.sv) | Provides an eight-byte instruction window and a valid bit for each halfword. | Carried over. |
| [`forwarding_unit.sv`](RTL/forwarding_unit.sv) | Selects a matching available producer over the sampled register value, with the newer candidate first. | Carried over. |
| [`hazard_unit.sv`](RTL/hazard_unit.sv) | Detects a load-use dependency on a nonzero integer destination in the single-issue pipeline. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Carried over. |
| [`integer_execute.sv`](RTL/integer_execute.sv) | Combines integer decode, immediate generation, and ALU execution into results, addresses, branch targets, and fault flags. | Carried over. |
| [`issue_unit.sv`](RTL/issue_unit.sv) | Admits zero, one, or two instructions according to operand availability, pair hazards, and lane restrictions. | Added. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Carried over. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`pc_control.sv`](RTL/pc_control.sv) | Advances by accepted instruction lengths and prioritizes redirects. | Carried over. |
| [`pipeline_control.sv`](RTL/pipeline_control.sv) | Chooses a redirect flush, a load-use bubble, or a hold while a multicycle operation is busy. | Carried over. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Updated. Adds read addresses `ra3`/`ra4`, data outputs `rd3`/`rd4`, and a second write address, value, and enable. Both writes ignore `x0`. |
| [`scoreboard.sv`](RTL/scoreboard.sv) | Derives busy and pending integer destinations from live pipeline producers. | Added. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Carried over. |

## Testbenches

- **Added** [`tb_dual_decode.sv`](TestBench/tb_dual_decode.sv), [`tb_four_port_reads.sv`](TestBench/tb_four_port_reads.sv), [`tb_issue.sv`](TestBench/tb_issue.sv), [`tb_pair_dependencies.sv`](TestBench/tb_pair_dependencies.sv), [`tb_scoreboard.sv`](TestBench/tb_scoreboard.sv).
- **Updated** [`tb_regfile.sv`](TestBench/tb_regfile.sv). Uses named ports and disables the new write lane when checking the original register ports.
- **Carried over** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_compressed.sv`](TestBench/tb_compressed.sv), [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_dual_decompress.sv`](TestBench/tb_dual_decompress.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_fetch_queue.sv`](TestBench/tb_fetch_queue.sv), [`tb_fetch_window.sv`](TestBench/tb_fetch_window.sv), [`tb_forward.sv`](TestBench/tb_forward.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_hazard.sv`](TestBench/tb_hazard.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv), [`tb_pc_dual.sv`](TestBench/tb_pc_dual.sv), [`tb_pipeline_control.sv`](TestBench/tb_pipeline_control.sv), [`tb_pipeline_precise.sv`](TestBench/tb_pipeline_precise.sv), [`tb_pipeline_registers.sv`](TestBench/tb_pipeline_registers.sv), [`tb_top_module.sv`](TestBench/tb_top_module.sv).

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
| [`E01.txt`](Proof/E01.txt) | [`tb_dual_decode`](TestBench/tb_dual_decode.sv) |
| [`E02.txt`](Proof/E02.txt) | [`tb_issue`](TestBench/tb_issue.sv) |
| [`E03.txt`](Proof/E03.txt) | [`tb_four_port_reads`](TestBench/tb_four_port_reads.sv), [`tb_regfile`](TestBench/tb_regfile.sv) |
| [`E04.txt`](Proof/E04.txt) | [`tb_pair_dependencies`](TestBench/tb_pair_dependencies.sv) |
| [`E05.txt`](Proof/E05.txt) | [`tb_scoreboard`](TestBench/tb_scoreboard.sv) |
