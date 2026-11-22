# Stage A · Single-cycle RV32I foundation

This snapshot follows the [baseline RTL](../RTL), [testbenches](../TestBench), and [memory images](../MEMFILES) in the repository root. See [study notes](STUDY.md) for instruction examples and [simulation proofs](Proof/) for recorded Vivado runs.

## Architecture change

The baseline already contains standalone pipeline registers. The Stage A CPU still executes one instruction per cycle through `PC → instruction ROM → decode and operand selection → ALU / data memory → writeback`.

Decode uses the full fetched instruction to select operands, immediates, memory width, and the writeback source. JAL and JALR write the sequential PC. Fault control suppresses writes and holds the faulting PC until reset. The standalone pipeline registers join the active datapath in Stage C.

## RTL module files

This folder contains 13 RTL files. Relative to the previous snapshot, it adds 0 files, updates 8, and carries over 5. The top-level module shows which files are active in the CPU. Some carried-over modules remain available for their original unit benches.

| RTL file | Function | Change from previous snapshot |
|---|---|---|
| [`ALU.sv`](RTL/ALU.sv) | Computes integer arithmetic, bitwise operations, shifts, comparisons, and the branch predicate. | Updated. Adds XOR, left and right shifts, signed and unsigned set-less-than, and direct signed/unsigned branch comparisons. |
| [`ALUControl.sv`](RTL/ALUControl.sv) | Maps the ALU operation class, `funct3`, and `funct7` to an internal function and checks legal combinations. | Updated. Separates register and immediate ALU decoding. Defaults the outputs and rejects invalid high-bit fields, including reserved shift encodings. |
| [`ControlUnit.sv`](RTL/ControlUnit.sv) | Decodes instruction classes and generates operand, branch, jump, memory, and writeback control. | Updated. Adds LUI, AUIPC, JAL and JALR controls. Classifies FENCE and the ECALL/EBREAK environment instructions and exposes illegal encodings. |
| [`data_memory.sv`](RTL/data_memory.sv) | Models byte-addressed data storage over 32-bit words with width selection, load extension, and access checks. | Updated. Maps byte addresses to word indices and byte lanes. Implements LB, LH, LW, LBU, LHU, SB, SH, and SW, with alignment and range checks. Reset suppresses stores and preserves RAM contents. |
| [`EX_MEM_Register.sv`](RTL/EX_MEM_Register.sv) | Stores results, effective addresses, and memory controls across the EX-to-MEM boundary. | Carried over. |
| [`ID_EX_Register.sv`](RTL/ID_EX_Register.sv) | Stores decoded instruction and operand information across the ID-to-EX boundary. | Carried over. |
| [`IF_ID_Register.sv`](RTL/IF_ID_Register.sv) | Stores instruction and fetch information across the IF-to-ID boundary. | Carried over. |
| [`imm_generator.sv`](RTL/imm_generator.sv) | Reconstructs I, S, B, U, and J immediates from the instruction fields. | Updated. Changes the input from a pre-extracted immediate to the full instruction. Reassembles signed I/S/B/J fields and the U field. |
| [`Instruction_memory.sv`](RTL/Instruction_memory.sv) | Reads little-endian instruction bytes from a `.mem` image and detects invalid fetch addresses. | Updated. Replaces ROM-side instruction field decoding with a full 32-bit instruction output and a fetch-fault output. Checks alignment and range before accessing the array. |
| [`MEM_WB_Register.sv`](RTL/MEM_WB_Register.sv) | Stores result and writeback information across the MEM-to-WB boundary. | Carried over. |
| [`PC.sv`](RTL/PC.sv) | Holds the fetch PC for the original single-instruction frontend. | Carried over. |
| [`RegesterFIle.sv`](RTL/RegesterFIle.sv) | Holds the 32 integer registers and enforces the read-zero, no-write behavior of `x0`. | Updated. Hardwires reads of `x0` to zero, suppresses writes to it, and uses clocked reset for integer register initialization. |
| [`top_module.sv`](RTL/top_module.sv) | Connects the processor datapath, execution control, memory, and architectural state. | Updated. Rewires full-word decode and uses ALU, load, PC+4, and upper-immediate writeback choices. Adds branch and jump targets, trap cause, and fault gating for register writes and memory operations. |

## Testbenches

- **Added** [`tb_alu.sv`](TestBench/tb_alu.sv), [`tb_alu_control.sv`](TestBench/tb_alu_control.sv), [`tb_control.sv`](TestBench/tb_control.sv), [`tb_immediate.sv`](TestBench/tb_immediate.sv), [`tb_jump_trap.sv`](TestBench/tb_jump_trap.sv), [`tb_memory.sv`](TestBench/tb_memory.sv), [`tb_regfile.sv`](TestBench/tb_regfile.sv).
- **Updated** [`tb_top_module.sv`](TestBench/tb_top_module.sv). Replaces the baseline timing-only run with checks of PC and destination register values for an RV32I instruction program.
- **Carried over** [`tb_EX_MEM_Register.sv`](TestBench/tb_EX_MEM_Register.sv), [`tb_ID_EX_Register.sv`](TestBench/tb_ID_EX_Register.sv), [`tb_IF_ID_Register.sv`](TestBench/tb_IF_ID_Register.sv), [`tb_MEM_WB_Register.sv`](TestBench/tb_MEM_WB_Register.sv).

## Memory images and program sources

| File | Purpose | Change |
|---|---|---|
| [`datamem.mem`](MEMFILES/datamem.mem) | Default word-oriented data RAM initialization. | Carried over |
| [`InstrMemFile.mem`](MEMFILES/InstrMemFile.mem) | Baseline instruction ROM image. | Carried over |
| [`regmem.mem`](MEMFILES/regmem.mem) | Baseline register initialization image retained in the folder. The Stage A and later integer register files initialize on reset. | Carried over |
| [`rv32i.mem`](MEMFILES/rv32i.mem) | RV32I instruction ROM used by the architectural sequence bench. | Added |

## Recorded Vivado checks

The entries below are the benches recorded for this stage's substeps. Carried-over source files are listed for reference. Use the proof for the exact test and source revision.

| Proof | Passing simulation tops |
|---|---|
| [`A01.txt`](Proof/A01.txt) | [`tb_alu`](TestBench/tb_alu.sv) |
| [`A02.txt`](Proof/A02.txt) | [`tb_alu_control`](TestBench/tb_alu_control.sv) |
| [`A03.txt`](Proof/A03.txt) | [`tb_control`](TestBench/tb_control.sv) |
| [`A04.txt`](Proof/A04.txt) | [`tb_regfile`](TestBench/tb_regfile.sv) |
| [`A05.txt`](Proof/A05.txt) | [`tb_memory`](TestBench/tb_memory.sv) |
| [`A06.txt`](Proof/A06.txt) | [`tb_immediate`](TestBench/tb_immediate.sv) |
| [`A07.txt`](Proof/A07.txt) | [`tb_jump_trap`](TestBench/tb_jump_trap.sv) |
| [`A08.txt`](Proof/A08.txt) | [`tb_top_module`](TestBench/tb_top_module.sv) |
