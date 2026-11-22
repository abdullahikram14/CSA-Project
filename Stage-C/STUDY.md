# Stage C — Five stages and one instruction per issue

Stages [A](../Stage-A/STUDY.md) and [B](../Stage-B/STUDY.md) provide decode, memory, and instruction expansion. Stage C connects IF, ID, EX, MEM and WB so multiple instructions are in flight. Architectural writes remain in program order.

| Module | Responsibility |
|---|---|
| `IF_ID_Register.sv` | Carries an instruction packet, PC, length and fetch/decode status into ID. |
| `ID_EX_Register.sv` | Carries the packet and sampled operands into EX. Holds an operation when EX waits. |
| `EX_MEM_Register.sv` | Carries the computed result, effective address, store data, write flags and fault state into MEM. |
| `MEM_WB_Register.sv` | Carries the final ALU or load value and destination eligibility into retirement. |
| `integer_execute.sv` | Wraps the earlier decoder, ALU and immediate generator. Computes branch, jump, link and load/store operands. |
| `hazard_unit.sv` | Detects a consumer of an EX load whose destination is a live nonzero source. |
| `forwarding_unit.sv` | Selects the newest eligible available producer. MEM wins over WB. x0 always returns zero. |
| `pipeline_control.sv` | Redirect clears the frontend. Load-use holds IF/ID and injects an EX bubble. A waiting execution unit instead holds EX. |
| `top_module.sv` | Connects packets, forwarding and the retirement interface. A trapped WB record describes the faulting instruction. |

A valid flag says a packet belongs to an instruction. Bubble means invalid rather than an instruction that happens to encode NOP. If `LW x4,0(x3)` is followed by `ADD x5,x4,x6`, the ADD holds one cycle and receives the load value by forwarding. If a branch redirects, younger packets are cleared before a wrong-path register write or store can occur.

`tb_pipeline_registers` distinguishes a stall from a flush. `tb_hazard`, `tb_forward`, and `tb_pipeline_control` check the control unit cases. `tb_top_module` checks the architectural PC/data stream at retirement. `tb_pipeline_precise` and the inherited compressed/jump benches exercise memory faults and flushed side effects.
