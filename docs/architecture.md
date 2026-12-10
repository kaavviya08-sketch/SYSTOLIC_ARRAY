# Architecture — 2×2 Systolic Array

The diagram represents the integration intent documented by the supplied `top.v` and `top_tb.v`. The input-buffer, control-unit and systolic-array implementation source files were not present in the uploaded ZIP, so this is a functional block-level diagram rather than a gate-level or source-complete schematic.

- Matrix A operands are injected along the PE rows.
- Matrix B operands are injected along the PE columns.
- Each PE performs a multiply-accumulate operation.
- The four PE accumulators provide the output matrix values.
- The control unit coordinates load, compute, clear and result capture.
