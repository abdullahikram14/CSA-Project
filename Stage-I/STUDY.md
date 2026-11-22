# Stage I — Packed signed INT8

Stage I adds an accelerator to the [RV32IMFC core](../Stage-H/STUDY.md) using the CUSTOM-0 opcode `0x0b`. Both source registers are packed as four signed bytes. Lanes are indexed from low byte to high byte. The lane products are signed 16-bit values and the reduction is signed 32-bit. Four products of -128 × -128 produce 65,536, which requires a sum wider than an individual product.

| Module | Responsibility |
|---|---|
| `int8_multiplier.sv` | Slices the four byte pairs, interprets them as signed, and produces the four products. |
| `dot_product_unit.sv` | Sign-extends lanes and adds the products. |
| `ai_accumulator.sv` | Holds a 32-bit running sum. Reset clears it and only a qualified retirement updates it. |
| `ai_decoder.sv` | Checks CUSTOM-0, funct7=0 and the defined funct3 values. Clear/read require zero source fields. |
| `ai_execution_unit.sv` | Selects the dot product, accumulator addition, clear value, or current accumulator. |
| `top_module.sv` | Executes the custom operation in the serialized first lane. Integer rd follows normal writeback. Accumulator changes commit at retirement. |

| funct3 | Operation |
|---|---|
| 000 | XDOTP4 writes the sum of the four products to rd. |
| 001 | XMAC4 adds the dot to the old accumulator and writes the updated value to both rd and the accumulator. Arithmetic wraps modulo 2³². |
| 010 | XACCCLR clears the accumulator and returns zero. |
| 011 | XACCREAD returns the accumulator without changing it. |

`ai_kernels/int8_kernels.c` contains row-major matrix multiplication using a transposed B and stride-one valid cross-correlation. `USE_XDOTP4` packs four bytes and emits the custom instruction. Scalar cleanup handles tails of one, two or three elements. The scalar implementation can serve as a reference. `start.S`, `kernels.ld` and `build.py` create the freestanding simulation image. `selftest.c` compares the software outputs with independent scalar reference loops.

`tb_int8_multiplier` enumerates all 65,536 signed byte pairs. `tb_dot_product`, `tb_ai_accumulator`, `tb_ai_decoder` and `tb_ai_execution` cover the individual modules. `tb_ai_cpu` exercises consecutive accumulator updates on the CPU. `tb_kernel_image` checks the linked test program's exit result.
