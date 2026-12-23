# Swynex Technologies — VLSI Design Internship (Curriculum V2 / Task 01: Specify Logic)

> **Notice:** This submission uses a fictional, synthetic practice dataset (`Input/practice-data.csv`). Additional edge-case inputs (`SYN-*`) are synthetic. No client data, personal records, credentials, or production systems are used.

## 1. Overview

This task specifies the logic of a simulated digital controller using the supplied practice dataset, documents explicit clock and reset assumptions, models the specification in Verilog HDL, and validates normal, missing-input, constraint-violation, and exhaustive test cases with reproducible simulation evidence.

## 2. Tools & Environment

- **Operating System:** Windows
- **Editor:** Visual Studio Code
- **HDL Simulator:** Xilinx Vivado 2023.2 — Vivado Simulator (XSim v2023.2), Behavioral Simulation
- **Language:** Verilog HDL (`timescale 1ns/1ps`, simulation resolution `1 ps`)
- **Portability:** Reproduction requires only the Verilog files in `Work/` and any Verilog-2001 simulator (such as Vivado XSim or Icarus Verilog). No local Vivado project path is required.

## 3. Folder Structure & Original-to-Output Workflow

```text
swynex-task01-specify-logic/
├── Input/                         # Untouched original files supplied by Swynex
│   ├── practice-data.csv          # 16 records, 6 fields (synthetic practice input)
│   ├── data-dictionary.csv        # Field names, examples, and meanings
│   ├── validation-template.csv    # Original blank validation template
│   ├── task-brief.pdf             # Assignment brief and rubric
│   ├── learning-guide.pdf         # Walkthrough guide
│   └── submission-checklist.pdf   # Pre-submission verification checklist
├── Work/                          # Working artifacts created from Input/
│   ├── truth-table.csv            # Copy of practice-data.csv + behavior_note column
│   ├── synthetic-edge-cases.csv   # Labeled synthetic edge cases (SYN-T01 to SYN-T03)
│   ├── digital_controller.v       # Synthesizable Verilog RTL model
│   └── tb_digital_controller.v    # Self-checking Verilog testbench
├── Output/                        # Final results and readable evidence
│   ├── validation-results.csv     # Completed validation log based on validation-template.csv
│   └── Evidence/
│       ├── sim_console.log        # Captured XSim simulation console log
│       └── waveform_overview.png  # Zoomed waveform screenshot (6 core signals)
└── README.md                      # This report
```

### Summary of Changes from Original Inputs
- **`Input/` files:** Preserved unchanged.
- **`Work/truth-table.csv`:** Copied from `Input/practice-data.csv`; kept all 6 original column names and 16 rows intact and added one column (`behavior_note`).
- **`Work/synthetic-edge-cases.csv`:** Added 3 clearly labeled synthetic test rows (`SYN-T01`, `SYN-T02`, `SYN-T03`) for normal, missing-input, and constraint-violation testing without modifying `practice-data.csv`.
- **`Output/validation-results.csv`:** Copied from `Input/validation-template.csv`, populated `T01`–`T03` with observed XSim evidence, and added `T04` for the exhaustive 16-row sweep.

## 4. Data Dictionary & Modeling Assumptions

### Field Definitions (from `Input/data-dictionary.csv`)

| Field | Example | Type / Unit (Documented) | Description |
| :--- | :---: | :--- | :--- |
| `case_id` | `T01` | Text identifier | Synthetic identifier; preserved as text (`T01`–`T16`) |
| `reset` | `0` | 1-bit logic `{0, 1}` (dimensionless) | Active-high reset control; fictional practice value |
| `enable` | `0` | 1-bit logic `{0, 1}` (dimensionless) | Active-high enable control; fictional practice value |
| `input_a` | `0` | 1-bit logic `{0, 1}` (dimensionless) | Controller input A; fictional practice value |
| `input_b` | `0` | 1-bit logic `{0, 1}` (dimensionless) | Controller input B; fictional practice value |
| `expected_output` | `0` | 1-bit logic `{0, 1}` (dimensionless) | Expected controller output; fictional practice value |

### Clock, Reset & Data Assumptions
- **Boolean equation:** `expected_output = (~reset) & enable & input_a & input_b` (evaluates to `1` only for `T08`, and `0` for the other 15 combinations).
- **Reset polarity & priority:** **Active-high reset** (`reset = 1` forces output to `0`, overriding `enable`, `input_a`, and `input_b`, as shown by `T09`–`T16`).
- **Disable behavior:** When `reset = 0` and `enable = 0`, the controller drives output to **`0`** rather than holding its previous value (shown by `T01`–`T04`).
- **Clocking assumption (added for RTL modeling):** `practice-data.csv` does not define a clock port. For RTL simulation, a single rising-edge clock (`clk`, `posedge clk`, 10 ns period / 100 MHz synthetic test clock) with **synchronous active-high reset** and 1-clock-cycle output latency is added as a documented modeling assumption. Inputs are assumed stable across `posedge clk` (driven on `negedge clk`, checked 1 ns after `posedge clk`).
- **Missing-value policy:** Blank or missing inputs are never silently replaced with `0`. In `Work/synthetic-edge-cases.csv`, `SYN-T02` leaves `input_a` blank; in Verilog simulation it is modeled as `1'bx` with `input_b = 1'b1` so the unknown propagates to `out = 1'bx` instead of being masked by `AND 0`.
- **ID naming convention:** Both `practice-data.csv` (`T01`–`T16`) and `validation-template.csv` (`T01`–`T03`) reuse `T01`–`T03`. Added synthetic rows use `SYN-*` prefixes (`SYN-T01`–`SYN-T03`) to avoid ambiguity.

## 5. Truth Table (`Work/truth-table.csv`)

Exhaustive coverage of all $2^4 = 16$ binary input combinations from `Input/practice-data.csv` (1 row outputs `1`, 15 rows output `0`).

| case_id | reset | enable | input_a | input_b | expected_output | behavior_note |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| T01 | 0 | 0 | 0 | 0 | 0 | Disabled - output forced to 0 |
| T02 | 0 | 0 | 0 | 1 | 0 | Disabled - output forced to 0 |
| T03 | 0 | 0 | 1 | 0 | 0 | Disabled - output forced to 0 |
| T04 | 0 | 0 | 1 | 1 | 0 | Disabled - output forced to 0 |
| T05 | 0 | 1 | 0 | 0 | 0 | Enabled - AND evaluates to 0 |
| T06 | 0 | 1 | 0 | 1 | 0 | Enabled - AND evaluates to 0 |
| T07 | 0 | 1 | 1 | 0 | 0 | Enabled - AND evaluates to 0 |
| T08 | 0 | 1 | 1 | 1 | 1 | Enabled - AND evaluates to 1 |
| T09 | 1 | 0 | 0 | 0 | 0 | Active-high reset - output forced to 0 |
| T10 | 1 | 0 | 0 | 1 | 0 | Active-high reset - output forced to 0 |
| T11 | 1 | 0 | 1 | 0 | 0 | Active-high reset - output forced to 0 |
| T12 | 1 | 0 | 1 | 1 | 0 | Active-high reset - output forced to 0 |
| T13 | 1 | 1 | 0 | 0 | 0 | Active-high reset overrides enable - output forced to 0 |
| T14 | 1 | 1 | 0 | 1 | 0 | Active-high reset overrides enable - output forced to 0 |
| T15 | 1 | 1 | 1 | 0 | 0 | Active-high reset overrides enable - output forced to 0 |
| T16 | 1 | 1 | 1 | 1 | 0 | Active-high reset overrides enable - output forced to 0 |

## 6. How to Reproduce

### Option A: Xilinx Vivado 2023.2 (XSim)
1. Open Vivado 2023.2 and create a new RTL project in a local directory outside `Input/`.
2. Add `Work/digital_controller.v` as a **Design Source**.
3. Add `Work/tb_digital_controller.v` as a **Simulation Source** and set `tb_digital_controller` as the simulation top module.
4. Click **Run Simulation → Run Behavioral Simulation**.
5. Simulation finishes at **`206 ns`** (`$finish`). Inspect the Tcl Console for `[PRACTICE-T01]`–`[PRACTICE-T16]` and `[VAL-T01]`–`[VAL-T03]`.
6. In the waveform window, keep `clk`, `reset`, `enable`, `input_a`, `input_b`, and `out` visible and click **Zoom Fit**.

### Option B: Icarus Verilog (Command Line or EDA Playground)
```bash
iverilog -o sim.out Work/digital_controller.v Work/tb_digital_controller.v
vvp sim.out
```
The testbench writes `dump.vcd` for inspection in GTKWave or EPWave.

## 7. Validation Summary (`Output/validation-results.csv`)

All results below are backed by observed simulator output in [`Output/Evidence/sim_console.log`](Output/Evidence/sim_console.log) and [`Output/Evidence/waveform_overview.png`](Output/Evidence/waveform_overview.png).

| test_id | test_case | Expected | Observed | Result | Evidence |
| :---: | :--- | :--- | :--- | :---: | :--- |
| T01 | Normal input | `out=1` for `rst=0 en=1 a=1 b=1` (practice `T08`) | `out=1 \| MATCH` at `176ns` | Pass | `sim_console.log` `[VAL-T01]`, `waveform_overview.png` |
| T02 | Missing or empty input | Flagged missing (not coerced to `0`); `out=x` for `rst=0 en=1 a=x b=1` (`SYN-T02`) | `out=x \| MATCH` at `186ns` | Pass | `sim_console.log` `[VAL-T02]`, `waveform_overview.png` |
| T03 | Constraint violation | Hardware forces `out=0`; bogus `exp=1` flagged as `MISMATCH` for `rst=1 en=1 a=1 b=1` (`SYN-T03`) | `out=0` vs `exp=1 \| MISMATCH` flagged at `196ns` | Pass | `sim_console.log` `[VAL-T03]`, `waveform_overview.png` |
| T04 | Exhaustive practice sweep | All 16 rows `T01`–`T16` match `practice-data.csv` (only `T08` outputs `1`) | 16/16 `MATCH` from `16ns` to `166ns` | Pass | `sim_console.log` `[PRACTICE-T01..T16]`, `waveform_overview.png` |

*Note on `T03`:* Marking `T03` as `Pass` validates the negative test criterion—the controller correctly enforced active-high reset (`out = 0`) and the testbench caught the invalid expectation (`exp = 1`) as a `MISMATCH`.

## 8. Limitations

- **Clock & timing omitted from source data:** `practice-data.csv` does not specify clock frequency, synchronous vs. asynchronous reset, propagation delay, setup/hold times, or clock-domain crossing behavior. The 100 MHz (`10 ns`) synchronous clock is a simulation assumption only.
- **No synthesis or hardware target sign-off:** Behavioral simulation only; synthesis, FPGA pin constraints, static timing analysis (STA), power/area (PPA), and board-level verification are outside the scope of Task 01.
- **Simulation-only unknown modeling:** `input_a = 1'bx` represents a missing/blank field strictly in digital simulation and does not model open-circuit analog voltage, metastability, or physical pull-up/pull-down behavior.
- **Hard-coded testbench vectors:** `tb_digital_controller.v` drives the 16 exhaustive vectors via a loop and the 3 validation cases directly, rather than parsing CSV files dynamically at simulation runtime.
- **Single-bit scope:** Only 1-bit scalar signals are specified; multi-bit datapaths and bus protocols are not covered.