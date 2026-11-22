# CSA Processor Project

**A five-stage dual-issue RV32IMFC processor with packed INT8 AI acceleration and an RVV integer subset.**

The `Taha` branch contains ten cumulative CPU snapshots. The last snapshot, [Stage RVV](Stage-RVV/README.md), includes selectable single- and dual-issue modes, floating-point CSRs, and 128-bit vector registers with 8-, 16-, and 32-bit integer elements. For the exact vector scope, see [RVV.md](Stage-RVV/RVV.md).

## Stage progression

| Stage | Processor change | RTL files | Vivado proofs |
|---|---|---:|---:|
| [Stage A · Single-cycle RV32I foundation](Stage-A/README.md) | Repairs the single-cycle base CPU. Completes integer ALU and control-flow paths and adds byte-addressed memory operations. | 13 | 8 |
| [Stage B · Compressed RV32C instructions](Stage-B/README.md) | Adds halfword-aligned fetch, compressed expansion, and 2- or 4-byte PC and link increments. | 14 | 5 |
| [Stage C · Five-stage single issue](Stage-C/README.md) | Connects IF, ID, EX, MEM, and WB with valid packets, forwarding, a load-use interlock, and ordered retirement. | 18 | 5 |
| [Stage D · Two-instruction fetch](Stage-D/README.md) | Builds a mixed-width fetch pair and an ordered two-entry queue. The backend still issues one instruction per cycle. | 22 | 4 |
| [Stage E · Pair admission and register ports](Stage-E/README.md) | Adds dual decode, dependency checks, an issue decision, and a four-read/two-write integer register file. | 26 | 5 |
| [Stage F · Asymmetric dual-issue execution](Stage-F/README.md) | Connects both EX lanes, cross-lane forwarding, dual-valid pipeline packets, and ordered retirement. | 31 | 5 |
| [Stage G · RV32M multicycle execution](Stage-G/README.md) | Adds the eight integer multiply, divide, and remainder instructions through the serialized first lane. | 35 | 4 |
| [Stage H · RV32F and floating-point CSRs](Stage-H/README.md) | Adds single-precision floating-point state, arithmetic and memory transfers, and `fflags`, `frm`, and `fcsr`. | 41 | 5 |
| [Stage I · Packed INT8 AI acceleration](Stage-I/README.md) | Adds four signed byte products, scalar dot-product reduction, a running accumulator, and matrix/convolution kernels. | 46 | 6 |
| [Stage RVV · Integer vector subset](Stage-RVV/README.md) | Adds 128-bit vector registers, 8/16/32-bit elements, vector configuration/CSRs, integer operations, masking, and unit-stride memory. | 51 | 4 |

## Final datapath

```mermaid
flowchart LR
    IF["IF: byte ROM and dual decompression"] --> Q["Two-entry fetch queue"]
    Q --> ID["ID: dual decode, dependency checks, issue"]
    ID --> EX0["EX slot 0: integer, control and memory"]
    ID --> EX1["EX slot 1: simple integer"]
    EX0 <--> EXT["Serialized M, FP, packed INT8 and RVV"]
    EX0 --> MEM["MEM: paired packets and shared data port"]
    EX1 --> MEM
    EXT -->|Vector element requests| MEM
    MEM --> WB["WB: ordered retirement and writeback"]
    MEM -.->|Forwarding| EX0
    MEM -.->|Forwarding| EX1
```

Both issue widths use the same core. Slot 1 accepts a younger simple integer instruction only when pair and operand checks permit it. The retirement interface reports each instruction's PC, raw instruction, canonical instruction, and integer writeback or trap status.

## Read and run a stage

- Open a stage README for the architecture change, the role of every RTL file, and the exact additions and updates relative to its predecessor. The [study guide](STUDY.md) explains the instruction formats and how to read the testbenches.
- Use RTL and testbench files from one snapshot. Set the bench as the simulation top and place the required `.mem` files in the simulation working directory.
- Read that stage's `Proof/` entry for the compiled source paths, Vivado 2019.1 commands, PASS results and input hashes. The branch records **51 substep proofs** and **61 passing testbench runs**.
- For an end-to-end starting point, run [Stage A's integer program](Stage-A/TestBench/tb_top_module.sv). For the final CPU, run [the vector program in both issue widths](Stage-RVV/TestBench/tb_vector_cpu.sv) and compare the [RVV integration proof](Stage-RVV/Proof/RVV04.txt).

Stages A through RVV use behavioral simulation on this branch.
