# Stage H — RV32F and floating-point CSRs

This extends [Stage G](../Stage-G/STUDY.md) with binary32 registers and arithmetic. Binary32 stores sign in bit 31, the biased exponent in bits 30:23, and fraction in bits 22:0. Normal values have an implicit leading 1. Exponent zero encodes zero or a subnormal. Exponent all ones encodes infinity or NaN. f0 is writable.

| Module | Responsibility |
|---|---|
| `fp_register_file.sv` | Holds 32 independent 32-bit FP registers. Reads three sources for fused multiply-add and writes the result at retirement. |
| `fpu.sv` | Decodes OP-FP and four fused opcodes, selects integer or FP writeback, manages divide/sqrt completion and returns exception flags. |
| `HardFloat_RV32.v` | Berkeley HardFloat primitives and the RISC-V specialization. Conversion to and from recoded values is internal. Arithmetic results enter the FPU wrapper as binary32. |
| `fp_load_store.sv` | Uses integer rs1 plus the I or S immediate as the address for FLW or FSW. Stores use FP rs2 data. Loads return an unmodified 32-bit pattern to the FP file. |
| `csr_unit.sv` | Covers CSR write, set and clear (register and immediate forms) for `fflags`, `frm` and `fcsr`. Produces the old CSR value for integer rd. Accrues flags at retirement. |
| `compressed_decoder.sv` | With `ENABLE_F`, expands C.FLW, C.FSW and their stack-pointer forms. |
| `rv_extension_lane.sv` | Coordinates M/F/CSR ownership of lane 0, advances side-effect metadata through MEM/WB, and writes FP state only when its instruction retires successfully. |
| `top_module.sv` | Uses the existing execution wait, memory and integer retirement paths for this lane. |

## FP instruction groups

| Group | Study point |
|---|---|
| FADD, FSUB, FMUL and fused multiply-add variants | A fused operation evaluates the product and sum with one final rounding. Watch rs3 in fused encodings. |
| FDIV and FSQRT | The divider/root core asserts readiness before accepting input and later marks the result valid. EX waits for that result. |
| FMIN/FMAX, compare and classify | Compare writes an integer predicate. Classify writes a bitmask for shape and sign. NaNs and signed zero require explicit selection rules. |
| FCVT and FMV | FCVT changes numeric representation and may raise flags. FMV transfers the 32-bit pattern. |
| FLW/FSW | Moves binary32 bits through the word memory port. Alignment and access faults still come from the memory path. |
| CSR read/write/set/clear | `fflags` is NV, DZ, OF, UF, NX from bit 4 to bit 0. `frm` selects dynamic rounding when the instruction's rm field is 111. The supported rounding codes are nearest-even, toward zero, down, up and nearest with ties to maximum magnitude. |

## HardFloat reading map

| Group | Vendor modules |
|---|---|
| Structural helpers | `reverse`, `lowMaskHiLo`, `lowMaskLoHi`, `countLeadingZeros`, `compressBy2`, `compressBy4`. |
| Representation and rounding | `fNToRecFN`, `recFNToFN`, `recFNToRawFN`, `isSigNaNRecFN`, `roundAnyRawFNToRecFN`, `roundRawFNToRecFN`. |
| Integer conversion | `iNToRawFN`, `iNToRecFN`, `recFNToIN`, `iNFromException`. |
| Fused arithmetic | `mulAddRecFNToRaw_preMul`, `mulAddRecFNToRaw_postMul`, `mulAddRecFNToRaw`, `mulAddRecFN`. |
| Other operations | `compareRecFN`, `divSqrtRecFNToRaw_small`, `divSqrtRecFN_small`. |

`tb_fp_register_file`, `tb_fpu`, `tb_fp_load_store` and `tb_csr_unit` isolate these details. `tb_f_pipeline` executes the assembled FP program and checks FP state, scalar conversion, flag accrual and compressed FP transfers. This core models the named floating-point CSRs. Its trap output stops the simulation program without a privileged trap-handler environment.
