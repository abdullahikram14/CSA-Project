# Processor study guide

Use one stage directory at a time. Stages are cumulative copies with their own RTL,
memory files and testbenches. Modules with the same name in two different stage
directories are separate revisions, so import only one stage per Vivado simulation.

| Stage | Study notes |
|---|---|
| A | [Integer datapath and the six base instruction formats](Stage-A/STUDY.md) |
| B | [Compressed instructions and mixed-width fetch](Stage-B/STUDY.md) |
| C | [Single-issue five-stage pipeline](Stage-C/STUDY.md) |
| D | [Two-instruction fetch](Stage-D/STUDY.md) |
| E | [Pair admission, register ports and scoreboard](Stage-E/STUDY.md) |
| F | [Dual execution, forwarding and retirement](Stage-F/STUDY.md) |
| G | [Integer multiplication and division](Stage-G/STUDY.md) |
| H | [Single-precision FP data path, rounding and CSRs](Stage-H/STUDY.md) |
| I | [Custom packed INT8 operations and software kernels](Stage-I/STUDY.md) |
| RVV | [Vector register and memory instructions](Stage-RVV/STUDY.md) |

## Reading the tests and proofs

1. Start with the stage's `STUDY.md` and `RTL/top_module.sv`. Walk a short instruction
   sequence from fetch to its next PC, register write or memory effect.
2. Open the relevant `TestBench/tb_*.sv` and check the expected results. Unit benches
   isolate a module. CPU benches look at retirement, register results, memory or fault state.
3. Open the corresponding `Proof/*.txt` for the substep and Vivado tool invocation.
   A proof belongs to the commit that produced it. Later substeps may change the RTL,
   testbench or memory hashes.
4. Use `MEMFILES/` in the simulation working directory. These files contain modeled
   instruction/data initialization. Some programs also include the original assembly.

For a first run, pick Stage A and set `tb_top_module` as the simulation top.
Import that stage's RTL sources, that one testbench and its memory files. Initialize
instruction memory with `rv32i.mem`, as selected by the bench. Run until the
testbench finishes and compare the printed PASS line with `Stage-A/Proof/A08.txt`.
For a command-line run, make a Vivado `units.prj` with one
`sv work "absolute-source-path"` line for each listed source in that proof and
`nosort` at the end. Compile it with `xvlog -prj units.prj`, then use the
`xelab` command recorded in the proof. Copy the stage's `.mem` files into the
run directory first so the relative memory names resolve.

Each substep verifies the bench listed in its own proof. A stage's final
integration bench checks the combined path. The project uses Vivado behavioral
simulation and has no board dependency.
