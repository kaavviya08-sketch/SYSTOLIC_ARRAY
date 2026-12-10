# Source inventory and provenance

All Verilog files in `rtl/` and `testbench/` were copied from the uploaded archive without changing their source contents.

The supplied archive contains these top-level integration references, but not the corresponding module source files:
- `input_buffer`
- `control_unit`
- `systolic_array`

The integrated simulation log and compile log were copied as evidence from the original Vivado run. The compile log identifies these dependencies by paths outside the archived project tree. No missing module source was synthesized, inferred or fabricated during packaging.
