# Stage RVV · Integer vector subset

This snapshot follows [Stage I](../Stage-I/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

Standard RVV encodings select a serialized slot-0 vector path. A separate 32-entry vector register file holds 128-bit values. Configuration selects LMUL 1 and 8-, 16-, or 32-bit elements. Arithmetic honors the active length, start index, mask, and retained destination elements.

A vector transfer sequences active elements through the same scalar data port. A memory fault records the failing element in `vstart` and retains completed prefix effects. The integrated test runs in both issue widths. [RVV.md](RVV.md) lists the supported subset and the requirements beyond it.

## RTL module files

This folder contains 51 RTL files. Relative to the previous snapshot, it adds 5 files, updates 1, and carries over 45. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ai_accumulator.sv`](RTL/ai_accumulator.sv) | Holds the 32-bit INT8 dot-product accumulator, updated on a qualified retirement. | Carried over. |
| [`ai_decoder.sv`](RTL/ai_decoder.sv) | Recognizes the supported CUSTOM-0 encodings and identifies accumulator writes. | Carried over. |
| [`ai_execution_unit.sv`](RTL/ai_execution_unit.sv) | Selects the packed dot product, accumulated value, clear value, or current accumulator. | Carried over. |
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`alu_lane0.sv`](RTL/alu_lane0.sv) | Runs the older integer instruction, including branch, jump, and load/store address generation. | Carried over. |
| [`alu_lane1.sv`](RTL/alu_lane1.sv) | Runs the younger simple integer operation. | Carried over. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Carried over. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`csr_unit.sv`](RTL/csr_unit.sv) | Handles CSR read/modify/write for `fflags`, `frm`, and `fcsr` and accrues exception flags at retirement. | Carried over. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`dependency_checker.sv`](RTL/dependency_checker.sv) | Checks within-pair read-after-write and write-after-write conflicts. | Carried over. |
| [`divider.sv`](RTL/divider.sv) | Iteratively computes signed and unsigned division and remainder, including RISC-V divide-by-zero behavior. | Carried over. |
| [`dot_product_unit.sv`](RTL/dot_product_unit.sv) | Sums four signed products into one 32-bit result. | Carried over. |
| [`dual_decoder.sv`](RTL/dual_decoder.sv) | Extracts register tags and source-use, destination-write, simple-operation, and serialization flags for both slots. | Carried over. |
| [`dual_decompress.sv`](RTL/dual_decompress.sv) | Locates and expands two instructions in the fetch window, preserving their raw words, lengths, and validity. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`fetch_queue.sv`](RTL/fetch_queue.sv) | Buffers two instructions in program order and retains the younger entry after a single pop. | Carried over. |
| [`fetch_unit.sv`](RTL/fetch_unit.sv) | Provides an eight-byte instruction window and a valid bit for each halfword. | Carried over. |
| [`forward_pair.sv`](RTL/forward_pair.sv) | Selects an operand from either MEM or WB lane, prioritizing the youngest matching producer. | Carried over. |
| [`forwarding_unit.sv`](RTL/forwarding_unit.sv) | Selects a matching available producer over the sampled register value, with the newer candidate first. | Carried over. |
| [`fp_load_store.sv`](RTL/fp_load_store.sv) | Decodes FLW/FSW and forms the scalar effective address and FP store data. | Carried over. |
| [`fp_register_file.sv`](RTL/fp_register_file.sv) | Provides 32 binary32 registers with three read ports for fused operations and one retirement write port. | Carried over. |
| [`fpu.sv`](RTL/fpu.sv) | Selects binary32 arithmetic, fused operations, comparisons, conversions, and multicycle divide/square root. | Carried over. |
| [`HardFloat_RV32.v`](RTL/HardFloat_RV32.v) | Bundles Berkeley HardFloat arithmetic, recoding, rounding, and conversion modules with the RISC-V specialization. | Carried over. |
| [`hazard_unit.sv`](RTL/hazard_unit.sv) | Detects a load-use dependency on a nonzero integer destination in the single-issue pipeline. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Carried over. |
| [`int8_multiplier.sv`](RTL/int8_multiplier.sv) | Slices two scalar operands into four signed byte pairs and produces their 16-bit products. | Carried over. |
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
| [`rv_extension_lane.sv`](RTL/rv_extension_lane.sv) | Coordinates M, FP, and FP CSR operations in slot 0 and carries their side-effect controls to retirement. | Carried over. |
| [`scoreboard.sv`](RTL/scoreboard.sv) | Derives busy and pending integer destinations from live pipeline producers. | Carried over. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Adds `vector_lane` to the extension mux. Arbitrates the existing data port between the scalar MEM record and vector element requests. Routes vector fault causes and gates vector advancement, integer writeback, and retirement. |
| [`vector_config.sv`](RTL/vector_config.sv) | Decodes the three `vset*` forms and computes `vl`, `vtype`, and unsupported-type behavior. | Added. |
| [`vector_integer.sv`](RTL/vector_integer.sv) | Performs selected elementwise integer operations, honoring element width, masking, and `vstart`. | Added. |
| [`vector_lane.sv`](RTL/vector_lane.sv) | Decodes vector instructions and CSRs, holds the lane for transfers, and commits vector state. | Added. |
| [`vector_memory.sv`](RTL/vector_memory.sv) | Sequences unit-stride element accesses and captures the failing index and cause. | Added. |
| [`vector_register_file.sv`](RTL/vector_register_file.sv) | Holds 32 128-bit registers and provides operand, old-destination, and `v0` mask reads. | Added. |

## Testbenches

- **Added** [`tb_vector_config.sv`](TestBench/tb_vector_config.sv), [`tb_vector_cpu.sv`](TestBench/tb_vector_cpu.sv), [`tb_vector_integer.sv`](TestBench/tb_vector_integer.sv), [`tb_vector_memory.sv`](TestBench/tb_vector_memory.sv).
- **Carried over** [`tb_ai_accumulator.sv`](TestBench/tb_ai_accumulator.sv), [`tb_ai_cpu.sv`](TestBench/tb_ai_cpu.sv), [`tb_ai_decoder.sv`](TestBench/tb_ai_decoder.sv), [`tb_ai_execution.sv`](TestBench/tb_ai_execution.sv), [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_alu_lanes.sv`](TestBench/tb_alu_lanes.sv), [`tb_compressed.sv`](TestBench/tb_compressed.sv), [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_csr_unit.sv`](TestBench/tb_csr_unit.sv), [`tb_divider.sv`](TestBench/tb_divider.sv), [`tb_dot_product.sv`](TestBench/tb_dot_product.sv), [`tb_dual_decode.sv`](TestBench/tb_dual_decode.sv), [`tb_dual_decompress.sv`](TestBench/tb_dual_decompress.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_f_pipeline.sv`](TestBench/tb_f_pipeline.sv), [`tb_fetch_queue.sv`](TestBench/tb_fetch_queue.sv), [`tb_fetch_window.sv`](TestBench/tb_fetch_window.sv), [`tb_forward.sv`](TestBench/tb_forward.sv), [`tb_forward_pair.sv`](TestBench/tb_forward_pair.sv), [`tb_four_port_reads.sv`](TestBench/tb_four_port_reads.sv), [`tb_fp_load_store.sv`](TestBench/tb_fp_load_store.sv), [`tb_fp_register_file.sv`](TestBench/tb_fp_register_file.sv), [`tb_fpu.sv`](TestBench/tb_fpu.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_hazard.sv`](TestBench/tb_hazard.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_int8_multiplier.sv`](TestBench/tb_int8_multiplier.sv), [`tb_issue.sv`](TestBench/tb_issue.sv), [`tb_issue_width.sv`](TestBench/tb_issue_width.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_kernel_image.sv`](TestBench/tb_kernel_image.sv), [`tb_m_pipeline.sv`](TestBench/tb_m_pipeline.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv), [`tb_mul_div_unit.sv`](TestBench/tb_mul_div_unit.sv), [`tb_multiplier.sv`](TestBench/tb_multiplier.sv), [`tb_pair_dependencies.sv`](TestBench/tb_pair_dependencies.sv), [`tb_paired_regs.sv`](TestBench/tb_paired_regs.sv), [`tb_pc_dual.sv`](TestBench/tb_pc_dual.sv), [`tb_pipeline_control.sv`](TestBench/tb_pipeline_control.sv), [`tb_pipeline_precise.sv`](TestBench/tb_pipeline_precise.sv), [`tb_pipeline_registers.sv`](TestBench/tb_pipeline_registers.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv), [`tb_retire.sv`](TestBench/tb_retire.sv), [`tb_scoreboard.sv`](TestBench/tb_scoreboard.sv), [`tb_top_module.sv`](TestBench/tb_top_module.sv).

## Memory images and program sources

| File | Purpose | Change |
|---|---|---|
| [`ai_program.mem`](MEMFILES/ai_program.mem) | Assembled bytes for the integrated INT8 instruction test. | Carried over |
| [`ai_program.S`](MEMFILES/ai_program.S) | Source for the CUSTOM-0 instruction and accumulator program. | Carried over |
| [`datamem.mem`](MEMFILES/datamem.mem) | Default word-oriented data RAM initialization. | Carried over |
| [`f_pipeline.mem`](MEMFILES/f_pipeline.mem) | Assembled bytes for the integrated F test. | Carried over |
| [`f_pipeline.S`](MEMFILES/f_pipeline.S) | Source for the FP, CSR, and compressed FP memory program. | Carried over |
| [`InstrMemFile.mem`](MEMFILES/InstrMemFile.mem) | Baseline instruction ROM image. | Carried over |
| [`kernel_data.mem`](MEMFILES/kernel_data.mem) | Initial data image for the linked C kernel self-test. | Carried over |
| [`kernels.mem`](MEMFILES/kernels.mem) | Instruction ROM for the linked C kernel self-test. | Carried over |
| [`m_pipeline.mem`](MEMFILES/m_pipeline.mem) | Assembled bytes for the integrated M test. | Carried over |
| [`m_pipeline.S`](MEMFILES/m_pipeline.S) | Source for the multiply/divide retirement program. | Carried over |
| [`mixed.mem`](MEMFILES/mixed.mem) | Assembled instruction bytes for the mixed-width program. | Carried over |
| [`mixed.S`](MEMFILES/mixed.S) | Source for the mixed-width RV32IC instruction image. | Carried over |
| [`regmem.mem`](MEMFILES/regmem.mem) | Baseline register initialization image retained in the folder. The Stage A and later integer register files initialize on reset. | Carried over |
| [`rv32i.mem`](MEMFILES/rv32i.mem) | RV32I instruction ROM used by the architectural sequence bench. | Carried over |
| [`vector_program.mem`](MEMFILES/vector_program.mem) | Assembled bytes for running the vector program in both issue modes. | Added |
| [`vector_program.S`](MEMFILES/vector_program.S) | Source for vector configuration, memory, arithmetic, CSR, and illegal-type checks. | Added |

## Kernel software

| File | Purpose | Change |
|---|---|---|
| [`build.py`](ai_kernels/build.py) | Builds the freestanding test ELF and converts it to simulation memory images. | Carried over |
| [`int8_kernels.c`](ai_kernels/int8_kernels.c) | Implements matrix multiplication and convolution with scalar and packed dot-product paths. | Carried over |
| [`int8_kernels.h`](ai_kernels/int8_kernels.h) | Declares the two kernel interfaces, operand layout, and output semantics. | Carried over |
| [`kernels.ld`](ai_kernels/kernels.ld) | Controls the memory layout of the freestanding executable. | Carried over |
| [`selftest.c`](ai_kernels/selftest.c) | Checks kernel outputs against scalar reference loops. | Carried over |
| [`start.S`](ai_kernels/start.S) | Initializes the stack, calls the self-test, and terminates with EBREAK. | Carried over |

## Recorded Vivado checks

The entries below are the benches recorded for this stage's substeps. Carried-over source files are listed for reference. Use the proof for the exact test and source revision.

| Proof | Passing simulation tops |
|---|---|
| [`RVV01.txt`](Proof/RVV01.txt) | [`tb_vector_config`](TestBench/tb_vector_config.sv) |
| [`RVV02.txt`](Proof/RVV02.txt) | [`tb_vector_integer`](TestBench/tb_vector_integer.sv) |
| [`RVV03.txt`](Proof/RVV03.txt) | [`tb_vector_memory`](TestBench/tb_vector_memory.sv) |
| [`RVV04.txt`](Proof/RVV04.txt) | [`tb_vector_cpu`](TestBench/tb_vector_cpu.sv) |
