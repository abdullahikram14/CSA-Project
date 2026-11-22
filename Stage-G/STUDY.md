# Stage G — RV32M

Stage G uses the [ordered dual-issue core](../Stage-F/STUDY.md) and adds register-to-register M operations. Opcode `0x33` with funct7 `0x01` selects M. Funct3 identifies the operation below.

| Funct3 | Instruction | Result |
|---|---|---|
| 000 | MUL | Low 32 bits of a 64-bit product. |
| 001 | MULH | High 32 bits, signed × signed. |
| 010 | MULHSU | High 32 bits, signed × unsigned. |
| 011 | MULHU | High 32 bits, unsigned × unsigned. |
| 100 / 101 | DIV / DIVU | Signed / unsigned quotient. Signed division rounds toward zero. |
| 110 / 111 | REM / REMU | Signed / unsigned remainder. Signed remainder has the dividend's sign. |

| Module | Responsibility |
|---|---|
| `multiplier.sv` | Extends inputs by their signedness, forms a wide product, and selects the requested half. |
| `divider.sv` | Restoring division. Shifts one dividend bit into the partial remainder, conditionally subtracts the denominator, and appends a quotient bit each iteration. Sign correction is applied at completion. |
| `mul_div_unit.sv` | Uses `start`, `busy` and `done` to select the registered multiplier response or iterative response. |
| `m_extension_lane.sv` | Recognizes M, starts it once in the serialized lane and holds EX until the result is valid. |
| `top_module.sv` | Selects the M value and commits it through ordinary integer writeback. A younger instruction observes that committed value. |

For `DIV -7,3`, the quotient is -2 and remainder -1. Division by zero returns all ones for the quotient and the dividend for the remainder, per the ISA. The signed overflow case `INT_MIN / -1` returns `INT_MIN` and remainder zero. These are arithmetic results, so they do not trigger a processor trap.

Read `tb_multiplier`, `tb_divider`, and `tb_mul_div_unit` for directed cases, then follow the register writes and execution wait in `tb_m_pipeline` with `MEMFILES/m_pipeline.S`.
