# Stage RVV — Standard vector encodings for an integer subset

This stage follows [Stage I](../Stage-I/STUDY.md). XDOTP4 multiplies four packed bytes and reduces them to one scalar. A vector operation keeps independent results for each element in a separate vector register file. Read [RVV.md](RVV.md) for the precise subset boundary. Full V 1.0 requires additional scalar and vector features.

| Term | Meaning here |
|---|---|
| VLEN | Storage per vector register, fixed at 128 bits. |
| SEW | Selected element width, 8, 16 or 32 bits. |
| LMUL | Register grouping. This stage supports one physical register per operand. |
| VLMAX | Elements in a register at the selected width, 16, 8 or 4 respectively. |
| vl | Active range end. The instruction operates on elements below vl. |
| vstart | First element eligible to run. Earlier elements keep their old values. |
| vill | An unsupported vector type. It sets vl to zero and subsequent vector arithmetic traps until a valid configuration is set. |
| v0 | Register available for data and the implicit mask source for masked instructions. |

| Module | Responsibility |
|---|---|
| `vector_config.sv` | Decodes `vsetvli`, `vsetivli` and `vsetvl`. Selects AVL from the immediate, scalar register, maximum request or old `vl` case. Computes the new length and the type legality. |
| `vector_register_file.sv` | Holds 32 registers. Supplies two vector operands, the old destination and v0's mask bits. Clocked writes occur at retirement or record the completed prefix of a trapping load. |
| `vector_integer.sv` | Handles add/subtract/reverse subtract, multiply, bitwise logic, shifts, moves and merge for the supported forms. Preserves masked and tail elements. |
| `vector_memory.sv` | Selects an active element, presents its address, allows a read to settle, transfers it and advances the index. Saves the first failing element in `vstart`. |
| `vector_lane.sv` | Chooses instruction family, checks legality, supplies vector CSRs, holds EX while memory is busy, and commits vector results and configuration. |
| `top_module.sv` | Routes RVV to the serialized lane. Vector transfers share the scalar memory port after older scalar transfers drain. Scalar lane 1 remains available for ordinary pairs. |

Configuration and arithmetic use opcode `0x57`. The arithmetic funct3 distinguishes vector/vector, vector/scalar and immediate forms. Funct6 distinguishes the operation and bit 25 controls masking. Unit-stride operations use vector load/store forms under opcodes `0x07` and `0x27`. This stage accepts single-field 8/16/32-bit transfers with memory element width equal to SEW.

`vsetivli t0,4,e8,m1,tu,mu` selects four active byte elements and returns 4 to t0. If v0 masks off element 2, its old destination byte remains. If `vstart=1`, element 0 remains even when unmasked. After successful vector execution, `vstart` is cleared. A unit-stride memory fault preserves earlier completed elements and reports a load/store fault. The core stops at the trap for this simulation.

`tb_vector_config` checks configuration and register addressing, `tb_vector_integer` checks masking, shifts and illegal type, and `tb_vector_memory` checks memory timing, masking and faults. `tb_vector_cpu` runs `MEMFILES/vector_program.S` assembled into `vector_program.mem` in both issue configurations. Watch `vl`, `vtype`, `vstart`, `vector_request`, `vector_wait`, and lane 0's retirement signal.

[RISC-V V 1.0 specification](https://github.com/riscvarchive/riscv-v-spec/blob/v1.0/v-spec.adoc)
