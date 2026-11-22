# Stage B — RV32C

Stage B uses the [Stage A integer datapath](../Stage-A/STUDY.md). It fetches a 16-bit halfword at every aligned PC. Low bits `11` select a 32-bit word. Any other pair selects a compressed encoding. A 32-bit word can start at an address with bit 1 set, so the ROM reads bytes across a word boundary when needed.

| Module | Change to study |
|---|---|
| `compressed_decoder.sv` | Expands RV32C forms to canonical RV32I instructions and reports reserved encodings. The three quadrants use low bits 00, 01 and 10. Compact registers map into x8–x15. Stack forms select x2. |
| `Instruction_memory.sv` | Checks each required byte before constructing the instruction. A final compressed halfword is legal even if a 32-bit fetch at the same address would overrun the ROM. |
| `PC.sv` and `top_module.sv` | The PC state is unchanged. Top now uses the original instruction length for sequential PC and jump link, decodes the expanded instruction, and accepts halfword-aligned control targets. |

The compressed families include register/immediate ALU instructions, stack and compact word loads and stores, conditional branches, direct jumps, register jumps and EBREAK. A C.JAL at PC 0 writes 2 into x1. A canonical 32-bit JAL at PC 6 writes 10. In both cases the target uses the original instruction PC. `ENABLE_F` gates compressed floating-point transfers for later stages.

`tb_expand` checks canonical words and illegal encodings, `tb_half_fetch` checks boundaries, `tb_compressed_pc` checks links, and `tb_compressed` checks signed arithmetic, load/store, branch and illegal behavior. Read `MEMFILES/mixed.S` alongside `mixed.mem` and `tb_mixed_image` for a program that mixes actual compressed and uncompressed bytes.
