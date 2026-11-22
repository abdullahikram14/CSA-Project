# Stage RVV

This stage follows Stage I and precedes Stage J. It uses the ratified RVV 1.0
instruction encodings for a simulation subset. One vector instruction issues
in the serialized first lane. The integer second lane stays available for
normal scalar pairs.

- 32 vector registers, fixed 128-bit VLEN, LMUL 1, SEW 8/16/32.
- `vsetvli`, `vsetivli`, `vsetvl`, and the `vl`, `vtype`, `vlenb`,
  `vstart`, `vxrm`, `vxsat` and `vcsr` CSRs.
- Selected integer add, subtract, reverse subtract, multiply, logic, shifts,
  vector moves and merge. Vector/vector, vector/scalar and immediate forms
  follow each supported instruction's legal encodings.
- Single-field unit-stride vector loads and stores when EEW matches SEW.
  Active lanes use the shared data-memory port. On a memory fault, prior
  elements retain their effects and the index is saved in `vstart`. The
  existing CPU trap interface stops simulation execution at the fault.
- Masked and tail elements retain their prior values. This is also a legal
  implementation choice for agnostic elements.

This subset does not advertise V or Zve32x compliance. Full V also needs scalar
D, 64-bit elements, register grouping and widening, additional memory modes,
mask and permutation instructions, reductions, fixed-point arithmetic, vector
floating point and comprehensive architectural verification.

Specification: https://github.com/riscvarchive/riscv-v-spec/blob/v1.0/v-spec.adoc
