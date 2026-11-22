# Stage F — Asymmetric dual execution and ordered retirement

[Stage E](../Stage-E/STUDY.md) supplies register values and issue decisions. Set `DUAL_ISSUE=0` to issue one instruction per cycle through the same pipeline. Set it to 1 to permit pairs.

| Module | Responsibility |
|---|---|
| `alu_lane0.sv` | Older lane. Uses integer execution for arithmetic, branches, jumps and memory operations. |
| `alu_lane1.sv` | Younger lane. Executes simple integer operations. The scheduler keeps control flow, memory and serialized extensions in lane 0. |
| `paired_register.sv` | Packs two lanes into each stage with distinct valid bits. Uses the ID/EX, EX/MEM or MEM/WB register according to its parameter. |
| `forward_pair.sv` | Resolves both producer lanes in MEM and WB for each consumer input. Newer stages in program order win: lane 1 wins within a stage, and MEM wins over WB. |
| `retire_unit.sv` | Commits WB validity in order, reports a trap in its lane, and blocks the younger lane after an older fault. Register writes require a valid nontrapping result and nonzero destination. |
| `top_module.sv` | Connects the bundle path, scoreboard and two register writebacks. Holds serial operations until older packets drain and younger ones can safely proceed. |

Read lane 0 from the low half of each packed trace output. `retire_valid` marks a retirement record, `retire_trap` identifies the faulting record, and `retire_writes` qualifies `retire_rd` and `retire_value` as an integer register write. `retire_raw` retains compressed halfwords, while `retire_insn` carries the canonical word. A trap record itself performs no integer write.

Study `tb_alu_lanes`, `tb_paired_regs`, `tb_forward_pair`, and `tb_retire` first. `tb_issue_width` compares the same program across modes and requires a real paired retirement. `tb_top_module` and `tb_pipeline_precise` check the larger architectural sequence and fault handling.
