# Stage D — Dual fetch with a single-issue backend

This is a frontend change over [Stage C](../Stage-C/STUDY.md). Fetch prepares two instructions and the backend can still consume one. Decode must find instruction 1 from instruction 0's actual length.

| Module | Responsibility |
|---|---|
| `fetch_unit.sv` | Reads an eight-byte window at the current PC and returns a validity bit per halfword. A widened address calculation prevents wraparound from becoming a valid ROM access. |
| `dual_decompress.sv` | Locates the second instruction at offset 2 or 4 and calls two compressed decoders. Records the raw word, expanded instruction, length and fault for both. |
| `fetch_queue.sv` | Holds ordered head and tail packets. A single pop shifts the tail to the head. Refills when the issue side consumes the remaining queue. Reset/redirect discards both. |
| `pc_control.sv` | Gives a redirect precedence. Advances by the accepted instruction lengths, including 4, 6 or 8 bytes for a pair. |
| `top_module.sv` | Connects the paired fetch side to the single-issue ID/EX path. The older packet always leaves first. |

Try a 16-bit instruction at PC 2 followed by a 32-bit word at PC 4. The next fetch address is PC 8 only after both packets enter the queue. If a branch flushes the younger packet, the redirected PC becomes the next fetch source. Read `tb_fetch_window`, `tb_dual_decompress`, `tb_fetch_queue`, and `tb_pc_dual` alongside those signals.
