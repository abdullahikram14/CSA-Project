# Stage C · Five-stage single issue

This snapshot follows [Stage B](../Stage-B/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

The CPU becomes `IF → IF/ID → ID → ID/EX → EX → EX/MEM → MEM → MEM/WB → WB`. Valid bits identify which packet slots contain an instruction. One instruction can issue into EX at a time.

MEM and WB forward completed values to EX. A consumer waits for a load in EX and an invalid bubble enters the execution path. Redirects clear younger packets. Writeback exposes the retiring PC, raw and canonical instruction, destination, result, and trap status.

## RTL module files

This folder contains 18 RTL files. Relative to the previous snapshot, it adds 4 files, updates 5, and carries over 9. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Carried over. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Updated. Adds the parameterized valid packet and stall/flush handling used to transfer execution results into MEM. |
| [`forwarding_unit.sv`](RTL/forwarding_unit.sv) | Selects a matching available producer over the sampled register value, with the newer candidate first. | Added. |
| [`hazard_unit.sv`](RTL/hazard_unit.sv) | Detects a load-use dependency on a nonzero integer destination in the single-issue pipeline. | Added. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Updated. Adds packet and validity storage plus hold and clear, allowing EX to retain or discard the incoming record. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Updated. Adds a parameterized packet payload with valid, stall, and flush controls while keeping the legacy fields. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Carried over. |
| [`integer_execute.sv`](RTL/integer_execute.sv) | Combines integer decode, immediate generation, and ALU execution into results, addresses, branch targets, and fault flags. | Added. Factors the integer datapath from the prior monolithic top into a reusable execution module. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Updated. Adds packet, validity and pipeline controls for the final ordered result record. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`pipeline_control.sv`](RTL/pipeline_control.sv) | Chooses a redirect flush, a load-use bubble, or a hold while a multicycle operation is busy. | Added. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Carried over. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Replaces single-cycle wiring with pipeline packets, memory-fault and redirect control, bypasses, and a writeback retirement interface. |

## Testbenches

- **Added** [`tb_forward.sv`](TestBench/tb_forward.sv), [`tb_hazard.sv`](TestBench/tb_hazard.sv), [`tb_pipeline_control.sv`](TestBench/tb_pipeline_control.sv), [`tb_pipeline_precise.sv`](TestBench/tb_pipeline_precise.sv), [`tb_pipeline_registers.sv`](TestBench/tb_pipeline_registers.sv).
- **Updated** [`tb_compressed.sv`](TestBench/tb_compressed.sv). Connects the trap outputs by name so the bench works with the expanded CPU interface.
- **Updated** [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv). Connects the trap outputs by name so the bench works with the expanded CPU interface.
- **Updated** [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv). Connects the trap outputs by name so the bench works with the expanded CPU interface.
- **Updated** [`tb_top_module.sv`](TestBench/tb_top_module.sv). Replaces single-cycle PC checks with checks of the architectural instruction sequence at retirement.
- **Carried over** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv).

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
| [`C01.txt`](Proof/C01.txt) | [`tb_pipeline_registers`](TestBench/tb_pipeline_registers.sv) |
| [`C02.txt`](Proof/C02.txt) | [`tb_hazard`](TestBench/tb_hazard.sv) |
| [`C03.txt`](Proof/C03.txt) | [`tb_forward`](TestBench/tb_forward.sv) |
| [`C04.txt`](Proof/C04.txt) | [`tb_pipeline_control`](TestBench/tb_pipeline_control.sv) |
| [`C05.txt`](Proof/C05.txt) | [`tb_compressed`](TestBench/tb_compressed.sv), [`tb_compressed_pc`](TestBench/tb_compressed_pc.sv), [`tb_jump_trap`](TestBench/tb_jump_trap.sv), [`tb_pipeline_precise`](TestBench/tb_pipeline_precise.sv), [`tb_top_module`](TestBench/tb_top_module.sv) |
