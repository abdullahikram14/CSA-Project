# Stage E — Decode two and decide whether they can issue together

[Stage D](../Stage-D/STUDY.md) supplies two packets. Stage E adds and verifies the pair-admission logic and the register-file ports required to feed two lanes. Stage F connects the second execution/retirement path.

| Module | Responsibility |
|---|---|
| `dual_decoder.sv` | Extracts register tags for both slots, marks which operands are read and which destination can be written, and classifies simple or serialized operations. |
| `issue_unit.sv` | Emits zero, one or two instructions. The head cannot be skipped. A second slot requires two available packets, enabled dual mode, a legal simple tail, and no pair or availability conflict. |
| `RegesterFIle.sv` | Four read ports and two write ports. Both write ports ignore x0. The higher port is the younger slot. |
| `dependency_checker.sv` | Detects within-pair RAW and WAW hazards using destination/source tags. A destination of x0 creates no dependency. |
| `scoreboard.sv` | Computes busy and pending bits from current stage tags. A busy result may already be forwardable. Pending identifies a producer whose value cannot be used yet. Flush clears its stage tag. |

RAW means the second instruction reads a register written by the first. WAW means both target the same register. `ADDI x3,x0,5` followed by `ADD x4,x3,x6` issues separately. Two independent ADDIs can share a pair. A younger integer instruction behind a serialized extension waits even with unrelated registers.

`tb_dual_decode`, `tb_issue`, `tb_four_port_reads`, `tb_pair_dependencies`, and `tb_scoreboard` exercise these decisions before the paths are wired together.
