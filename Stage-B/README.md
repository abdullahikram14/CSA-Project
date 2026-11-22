# Stage B · Compressed RV32C instructions

This snapshot follows [Stage A](../Stage-A/README.md). See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

The ROM fetches a halfword first. Low bits `11` identify a 32-bit instruction. Other values select the compressed decoder. It emits a canonical word into the existing integer decoder while the CPU keeps the original instruction length.

Instruction length controls the sequential PC and the link value. Redirects can land on a halfword boundary, including a 32-bit instruction crossing two aligned words. Stage B still executes one instruction per cycle.

## RTL module files

This folder contains 14 RTL files. Relative to the previous snapshot, it adds 1 files, updates 2, and carries over 11. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Carried over. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Carried over. |
| [`compressed_decoder.sv`](RTL/compressed_decoder.sv) | Expands RV32C halfwords into canonical instructions, flags reserved encodings, and supports optional compressed FP transfers. | Added. Adds compressed quadrant decoding, compact register mapping, stack-relative forms, and compressed ALU, load/store, branch, jump, and EBREAK expansion. Gates compressed FP memory forms with `ENABLE_F`. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Carried over. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Carried over. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Carried over. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Updated. Accepts halfword-aligned addresses, reads the second halfword only for a 32-bit instruction, and detects truncated fetches. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Carried over. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Carried over. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Selects the canonical expanded word, includes reserved compressed encodings in illegal-instruction detection, and chooses PC+2 or PC+4 for sequencing and link. |

## Testbenches

- **Added** [`tb_compressed.sv`](TestBench/tb_compressed.sv), [`tb_compressed_pc.sv`](TestBench/tb_compressed_pc.sv), [`tb_expand.sv`](TestBench/tb_expand.sv), [`tb_half_fetch.sv`](TestBench/tb_half_fetch.sv), [`tb_mixed_image.sv`](TestBench/tb_mixed_image.sv).
- **Carried over** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv), [`tb_top_module.sv`](TestBench/tb_top_module.sv).

## Memory images and program sources

| File | Purpose | Change |
|---|---|---|
| [`datamem.mem`](MEMFILES/datamem.mem) | Default word-oriented data RAM initialization. | Carried over |
| [`InstrMemFile.mem`](MEMFILES/InstrMemFile.mem) | Baseline instruction ROM image. | Carried over |
| [`mixed.mem`](MEMFILES/mixed.mem) | Assembled instruction bytes for the mixed-width program. | Added |
| [`mixed.S`](MEMFILES/mixed.S) | Source for the mixed-width RV32IC instruction image. | Added |
| [`regmem.mem`](MEMFILES/regmem.mem) | Baseline register initialization image retained in the folder. The Stage A and later integer register files initialize on reset. | Carried over |
| [`rv32i.mem`](MEMFILES/rv32i.mem) | RV32I instruction ROM used by the architectural sequence bench. | Carried over |

## Recorded Vivado checks

The entries below are the benches recorded for this stage's substeps. Carried-over source files are listed for reference. Use the proof for the exact test and source revision.

| Proof | Passing simulation tops |
|---|---|
| [`B01.txt`](Proof/B01.txt) | [`tb_expand`](TestBench/tb_expand.sv) |
| [`B02.txt`](Proof/B02.txt) | [`tb_half_fetch`](TestBench/tb_half_fetch.sv) |
| [`B03.txt`](Proof/B03.txt) | [`tb_compressed_pc`](TestBench/tb_compressed_pc.sv) |
| [`B04.txt`](Proof/B04.txt) | [`tb_compressed`](TestBench/tb_compressed.sv) |
| [`B05.txt`](Proof/B05.txt) | [`tb_mixed_image`](TestBench/tb_mixed_image.sv) |
