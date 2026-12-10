# 2×2 Systolic Array — Day 1 Implementation

This repository contains the source files and selected Vivado evidence available in the supplied Day 1 project archive.

## Repository contents

| Directory | Contents |
|---|---|
| `rtl/` | Verilog RTL files present in the supplied archive |
| `testbench/` | Module-level testbenches and integrated `top_tb.v` |
| `simulation/logs/` | XSim compile, elaboration and simulation logs |
| `simulation/waveforms/` | Native Vivado XSim `.wdb` waveform databases |
| `synthesis/` | Synthesis run log and utilization report |
| `implementation/` | Implementation log, routed timing, utilization, DRC, power and route reports |
| `constraints/` | Timing constraint file |
| `docs/` | Architecture diagram and documentation |

## Design overview

The integrated top-level design is intended to connect four functional blocks:

1. **Input buffer** — stores matrix elements and schedules operand delivery.
2. **Processing element (PE)** — performs signed multiplication and accumulation.
3. **2×2 systolic array** — connects four PEs and forwards operands between them.
4. **Control unit / output controller** — sequences loading, computation and result capture.

The top-level testbench loads:

A = `[[1, 2], [3, 4]]`

B = `[[5, 6], [7, 8]]`

Expected product:

`A × B = [[19, 22], [43, 50]]`

See [the architecture diagram](docs/architecture.svg).

## Simulation result captured in the supplied archive

The supplied XSim simulation log reports:

```text
FSM entered COMPUTE at time 135000
Captured result matrix:
[19 22]
[43 50]
PASS: Integrated matrix multiplication verified.
```

The original log reports a 1 ps simulation time resolution and `$finish` at 206 ns.

## Synthesis and implementation status

The included Vivado logs and reports are retained as evidence from the supplied project:

- **Synthesis:** completed with 0 errors, 1 critical warning and 0 warnings, according to the synthesis run log.
- **Implementation:** routing completed and the route-status report lists 2,884 fully routed nets and 0 routing errors.
- **Timing:** timing is **not met** in the routed timing report. It reports 58 setup-failing endpoints, worst setup slack of **−3.196 ns**, and total setup violation of **−96.163 ns**. This must be addressed before claiming timing closure.

The target part recorded in the reports is `xc7z020clg484-1` (Zynq-7000 family).

## Important source completeness note

The uploaded ZIP does **not** contain the following RTL source files, although the top-level design and the original Vivado simulation compile log reference them:

- `input_buffer.v`
- `control_unit.v`
- `systolic_array.v`

They have intentionally **not** been recreated or replaced in this repository. The RTL snapshot therefore documents the files actually present in the supplied archive, but it is not yet a self-contained, clean-room rebuildable Vivado project. Add the original versions of these three files before attempting to recreate the integrated simulation from source.

The original archive also does not contain exported waveform screenshot images. The native `.wdb` waveform databases are included; open them in Vivado XSim and export screenshots for the GitHub evidence folder if screenshots are required.

## Opening the waveforms

1. Open Vivado.
2. Open the relevant `.wdb` file from `simulation/waveforms/`.
3. If Vivado asks for a simulation design, open the corresponding simulation run or use the matching testbench.
4. Arrange the required signals in the waveform window.
5. Use **File → Export → Waveform** (or the waveform window's screenshot/export option available in your Vivado version) to save a PNG.
6. Place exported images in `simulation/waveforms/screenshots/`.

## Reproducibility

The included logs document the previous run; they do not guarantee that the extracted RTL can be rebuilt independently because the three dependencies above are missing and the original project referenced files stored outside the uploaded archive.

## Suggested Git workflow

```bash
git init
git add .
git commit -m "Add Day 1 systolic array RTL, testbenches and Vivado results"
git branch -M main
git remote add origin <YOUR_GITHUB_REPOSITORY_URL>
git push -u origin main
```

Replace the remote URL with your own GitHub repository URL.
