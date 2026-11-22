# Stage H · RV32F and floating-point CSRs

This snapshot follows [Stage G](../Stage-G/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

The first lane now coordinates M, FP, and FP CSR work. FP instructions read a separate register file. The HardFloat-backed datapath returns binary32 results and flags. Long operations hold EX until the result is available, and FP/CSR side effects travel with retirement controls.

FLW and FSW reuse the scalar data port. The top enables the pre-existing compressed FP decoding in the mixed-width frontend. Floating-point control covers the three named CSRs and the project retains its simulation trap interface.

## RTL module files

This folder contains 41 RTL files. Relative to the previous snapshot, it adds 6 files, updates 1, and carries over 34. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`alu_lane0.sv`](RTL/alu_lane0.sv) | Runs the older integer instruction, including branch, jump, and load/store address generation. | Carried over. |
| [`alu_lane1.sv`](RTL/alu_lane1.sv) | Runs the younger simple integer operation. | Carried over. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Carried over. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`csr_unit.sv`](RTL/csr_unit.sv) | Handles CSR read/modify/write for `fflags`, `frm`, and `fcsr` and accrues exception flags at retirement. | Added. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`dependency_checker.sv`](RTL/dependency_checker.sv) | Checks within-pair read-after-write and write-after-write conflicts. | Carried over. |
| [`divider.sv`](RTL/divider.sv) | Iteratively computes signed and unsigned division and remainder, including RISC-V divide-by-zero behavior. | Carried over. |
| [`dual_decoder.sv`](RTL/dual_decoder.sv) | Extracts register tags and source-use, destination-write, simple-operation, and serialization flags for both slots. | Carried over. |
| [`dual_decompress.sv`](RTL/dual_decompress.sv) | Locates and expands two instructions in the fetch window, preserving their raw words, lengths, and validity. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`fetch_queue.sv`](RTL/fetch_queue.sv) | Buffers two instructions in program order and retains the younger entry after a single pop. | Carried over. |
| [`fetch_unit.sv`](RTL/fetch_unit.sv) | Provides an eight-byte instruction window and a valid bit for each halfword. | Carried over. |
| [`forward_pair.sv`](RTL/forward_pair.sv) | Selects an operand from either MEM or WB lane, prioritizing the youngest matching producer. | Carried over. |
| [`forwarding_unit.sv`](RTL/forwarding_unit.sv) | Selects a matching available producer over the sampled register value, with the newer candidate first. | Carried over. |
| [`fp_load_store.sv`](RTL/fp_load_store.sv) | Decodes FLW/FSW and forms the scalar effective address and FP store data. | Added. |
| [`fp_register_file.sv`](RTL/fp_register_file.sv) | Provides 32 binary32 registers with three read ports for fused operations and one retirement write port. | Added. |
| [`fpu.sv`](RTL/fpu.sv) | Selects binary32 arithmetic, fused operations, comparisons, conversions, and multicycle divide/square root. | Added. |
| [`HardFloat_RV32.v`](RTL/HardFloat_RV32.v) | Bundles Berkeley HardFloat arithmetic, recoding, rounding, and conversion modules with the RISC-V specialization. | Added. |
| [`hazard_unit.sv`](RTL/hazard_unit.sv) | Detects a load-use dependency on a nonzero integer destination in the single-issue pipeline. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Carried over. |
| [`integer_execute.sv`](RTL/integer_execute.sv) | Combines integer decode, immediate generation, and ALU execution into results, addresses, branch targets, and fault flags. | Carried over. |
| [`issue_unit.sv`](RTL/issue_unit.sv) | Admits zero, one, or two instructions according to operand availability, pair hazards, and lane restrictions. | Carried over. |
| [`m_extension_lane.sv`](RTL/m_extension_lane.sv) | Claims M instructions, starts the arithmetic unit, and holds EX until its result is ready. | Carried over. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Carried over. |
| [`mul_div_unit.sv`](RTL/mul_div_unit.sv) | Selects the registered multiplication response or iterative division response. | Carried over. |
| [`multiplier.sv`](RTL/multiplier.sv) | Selects the low or high product word for the four RV32M multiply forms. | Carried over. |
| [`paired_register.sv`](RTL/paired_register.sv) | Packages two independently valid instruction records into the selected EX, MEM, or WB register. | Carried over. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`pc_control.sv`](RTL/pc_control.sv) | Advances by accepted instruction lengths and prioritizes redirects. | Carried over. |
| [`pipeline_control.sv`](RTL/pipeline_control.sv) | Chooses a redirect flush, a load-use bubble, or a hold while a multicycle operation is busy. | Carried over. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Carried over. |
| [`retire_unit.sv`](RTL/retire_unit.sv) | Orders the two WB records and gates writes on validity, destination, and fault status. | Carried over. |
| [`rv_extension_lane.sv`](RTL/rv_extension_lane.sv) | Coordinates M, FP, and FP CSR operations in slot 0 and carries their side-effect controls to retirement. | Added. |
| [`scoreboard.sv`](RTL/scoreboard.sv) | Derives busy and pending integer destinations from live pipeline producers. | Carried over. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Replaces the M-only lane instance with `rv_extension_lane`, connects valid EX advance and retirement, adds a shared extension result/control mux, and defaults `ENABLE_F` to 1. |

## Testbenches

- **Added** [`tb_csr_unit.sv`](TestBench/tb_csr_unit.sv), [`tb_f_pipeline.sv`](TestBench/tb_f_pipeline.sv), [`tb_fp_load_store.sv`](TestBench/tb_fp_load_store.sv), [`tb_fp_register_file.sv`](TestBench/tb_fp_register_file.sv), [`tb_fpu.sv`](TestBench/tb_fpu.sv).
- **Carried over** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_alu_lanes.sv`](TestBench/tb_alu_lanes.sv), [`tb_compressed.sv`](TestBench/tb_compressed.sv), [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_divider.sv`](TestBench/tb_divider.sv), [`tb_dual_decode.sv`](TestBench/tb_dual_decode.sv), [`tb_dual_decompress.sv`](TestBench/tb_dual_decompress.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_fetch_queue.sv`](TestBench/tb_fetch_queue.sv), [`tb_fetch_window.sv`](TestBench/tb_fetch_window.sv), [`tb_forward.sv`](TestBench/tb_forward.sv), [`tb_forward_pair.sv`](TestBench/tb_forward_pair.sv), [`tb_four_port_reads.sv`](TestBench/tb_four_port_reads.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_hazard.sv`](TestBench/tb_hazard.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_issue.sv`](TestBench/tb_issue.sv), [`tb_issue_width.sv`](TestBench/tb_issue_width.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_m_pipeline.sv`](TestBench/tb_m_pipeline.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv), [`tb_mul_div_unit.sv`](TestBench/tb_mul_div_unit.sv), [`tb_multiplier.sv`](TestBench/tb_multiplier.sv), [`tb_pair_dependencies.sv`](TestBench/tb_pair_dependencies.sv), [`tb_paired_regs.sv`](TestBench/tb_paired_regs.sv), [`tb_pc_dual.sv`](TestBench/tb_pc_dual.sv), [`tb_pipeline_control.sv`](TestBench/tb_pipeline_control.sv), [`tb_pipeline_precise.sv`](TestBench/tb_pipeline_precise.sv), [`tb_pipeline_registers.sv`](TestBench/tb_pipeline_registers.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv), [`tb_retire.sv`](TestBench/tb_retire.sv), [`tb_scoreboard.sv`](TestBench/tb_scoreboard.sv), [`tb_top_module.sv`](TestBench/tb_top_module.sv).

## Memory images and program sources

| File | Purpose | Change |
|---|---|---|
| [`datamem.mem`](MEMFILES/datamem.mem) | Default word-oriented data RAM initialization. | Carried over |
| [`f_pipeline.mem`](MEMFILES/f_pipeline.mem) | Assembled bytes for the integrated F test. | Added |
| [`f_pipeline.S`](MEMFILES/f_pipeline.S) | Source for the FP, CSR, and compressed FP memory program. | Added |
| [`InstrMemFile.mem`](MEMFILES/InstrMemFile.mem) | Baseline instruction ROM image. | Carried over |
| [`m_pipeline.mem`](MEMFILES/m_pipeline.mem) | Assembled bytes for the integrated M test. | Carried over |
| [`m_pipeline.S`](MEMFILES/m_pipeline.S) | Source for the multiply/divide retirement program. | Carried over |
| [`mixed.mem`](MEMFILES/mixed.mem) | Assembled instruction bytes for the mixed-width program. | Carried over |
| [`mixed.S`](MEMFILES/mixed.S) | Source for the mixed-width RV32IC instruction image. | Carried over |
| [`regmem.mem`](MEMFILES/regmem.mem) | Baseline register initialization image retained in the folder. The Stage A and later integer register files initialize on reset. | Carried over |
| [`rv32i.mem`](MEMFILES/rv32i.mem) | RV32I instruction ROM used by the architectural sequence bench. | Carried over |

## Recorded Vivado checks

The entries below are the benches recorded for this stage's substeps. Carried-over source files are listed for reference. Use the proof for the exact test and source revision.

| Proof | Passing simulation tops |
|---|---|
| [`H01.txt`](Proof/H01.txt) | [`tb_fp_register_file`](TestBench/tb_fp_register_file.sv) |
| [`H02.txt`](Proof/H02.txt) | [`tb_fpu`](TestBench/tb_fpu.sv) |
| [`H03.txt`](Proof/H03.txt) | [`tb_fp_load_store`](TestBench/tb_fp_load_store.sv) |
| [`H04.txt`](Proof/H04.txt) | [`tb_csr_unit`](TestBench/tb_csr_unit.sv) |
| [`H05.txt`](Proof/H05.txt) | [`tb_f_pipeline`](TestBench/tb_f_pipeline.sv) |
