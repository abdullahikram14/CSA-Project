# Stage A — RV32I foundations

Read [`RTL/top_module.sv`](RTL/top_module.sv) with the pipeline registers collapsed in the source browser. Stage A executes one instruction per clock. The PC addresses the instruction ROM, decode produces the operation and operands, the ALU computes the result or effective address, memory handles loads/stores, and the register file writes the selected value on the clock edge.

## Instruction formats

| Format | Key bits | Examples and purpose |
|---|---|---|
| R | `funct7[31:25], rs2[24:20], rs1[19:15], funct3[14:12], rd[11:7], opcode[6:0]` | ADD, SUB, XOR, SLL, SLT, SLTU. Both operands come from registers. |
| I | `imm[11:0]=instr[31:20]` with rs1 and rd | ADDI, loads, JALR. Shift-immediate operations use the low five bits as the shift count and check the high bits for a legal operation. |
| S | `imm={instr[31:25],instr[11:7]}` | SB, SH, SW. rs1 supplies the base and rs2 the data. |
| B | `imm={instr[31],instr[7],instr[30:25],instr[11:8],1'b0}` | Conditional branches. Offsets are signed, relative to the instruction PC. |
| U | `imm={instr[31:12],12'b0}` | LUI writes the upper immediate. AUIPC adds it to the instruction PC. |
| J | `imm={instr[31],instr[19:12],instr[20],instr[30:21],1'b0}` | JAL jumps relative to the instruction PC and writes the sequential PC to rd. |

All base instructions include the seven-bit opcode at the low end. Immediate sign extension occurs before addition. Branch and JAL immediates already include their low zero bit. JALR computes `(rs1 + imm) & ~1`. The base stage verifies four-byte target alignment.

## Module map

| File | Role and signals to watch |
|---|---|
| `ALU.sv` | Integer arithmetic, bitwise logic, shifts, and comparisons. Watch `rs`, `rt`, `ALUctrlInput`, `rd` and `branchCond`. Signed comparisons use signed operands. Right shift fills zero for SRL and repeats the sign for SRA. |
| `ALUControl.sv` | Translates the instruction's ALU class, funct3, and funct7 to the internal function. Check `illegal` when high bits are reserved. ADDI accepts a signed 12-bit immediate regardless of its high bits. |
| `ControlUnit.sv` | Classifies the opcode and checks legal variants. Produces register and memory enables, a branch/jump selection, immediate selection, and upper/PC-relative controls. |
| `RegesterFIle.sv` | Two asynchronous reads and one clocked write. x0 always reads zero and ignores writes. The spelling is inherited from the starting repository. |
| `Instruction_memory.sv` | Reads four consecutive little-endian bytes into an instruction word. Reports address or range failure before indexing past the ROM. |
| `data_memory.sv` | Uses byte addresses over 32-bit words. The low address bits select a byte or halfword. LB/LH sign extend, LBU/LHU zero extend, and stores update only selected bytes. Range/alignment faults suppress the access. |
| `imm_generator.sv` | Reassembles I/S/B/U/J immediates, taking sign bits from the instruction. |
| `PC.sv` | State register for the current PC. Reset returns to the initial fetch address. |
| `top_module.sv` | Connects the CPU, chooses sequential or target PC and ALU/load/PC-link writeback, and suppresses effects on a fault. The simulation trap outputs report a cause and hold execution. |
| `IF_ID_Register.sv` | Legacy standalone instruction and PC+4 latch. Stage C puts pipeline storage into the CPU path. |
| `ID_EX_Register.sv` | Legacy decode-to-execute storage for operands and control. |
| `EX_MEM_Register.sv` | Legacy execute-to-memory storage for results and store control. |
| `MEM_WB_Register.sv` | Legacy memory-to-writeback storage for result and destination. |

## Follow one program

For `ADDI x1,x0,-16`, read zero, build immediate `fffffff0`, add, then observe x1 change on the rising edge. For `SB` at byte offset 1, inspect the word before and after the store. Only bits 15:8 should change. For a taken branch, compare the old PC, the signed immediate and the next PC.

`tb_alu`, `tb_alu_control`, `tb_control`, `tb_regfile`, `tb_memory`, and `tb_immediate` isolate the blocks. `tb_jump_trap` exercises a redirect and a fault. `tb_top_module` uses the RV32I program in `MEMFILES/rv32i.mem` to check PC and destination values across instruction classes. The original ROM/data files are in `MEMFILES/`. Register reset defines the starting state. Each `Proof/A*.txt` binds a Vivado result to the corresponding substep commit.
