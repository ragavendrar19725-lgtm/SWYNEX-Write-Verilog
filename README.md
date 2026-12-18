# SWYNEX VLSI Design Internship - Task 2: Write Verilog

Digital controller (simulated) - a small synthesizable Verilog logic module,
validated against every case in the supplied practice data.

## What the module does

`src/digital_controller.v` implements this rule, which I derived directly
from the truth table in `data/practice-data.csv`:

    output_y = (~reset) & enable & input_a & input_b

Reset has the highest priority and forces the output low. When the
controller is not in reset, the output goes high only when the controller
is enabled and both inputs are high. Out of the 16 supplied cases, only
T08 (reset=0, enable=1, input_a=1, input_b=1) expects a 1, and the
simulation confirms the module produces exactly that.

## Files

| Path | What it is |
|---|---|
| `src/digital_controller.v` | Synthesizable Verilog source (the deliverable) |
| `tb/digital_controller_tb.v` | Self-checking testbench covering T01-T16 |
| `data/practice-data.csv` | Supplied practice input, unchanged |
| `data/data-dictionary.csv` | Supplied field definitions, unchanged |
| `evidence/simulation-log.txt` | Actual simulator output, all 16 cases PASS |
| `evidence/validation.csv` | Expected vs observed for every case |
| `evidence/waveform.png` | Waveform of the full simulation |
| `evidence/digital_controller.vcd` | Waveform dump for GTKWave |

## How to reproduce

You need Icarus Verilog (`iverilog` and `vvp`). From the repository root:

    iverilog -o evidence/sim src/digital_controller.v tb/digital_controller_tb.v
    vvp evidence/sim

The testbench applies one practice case every 10 ns, compares the observed
output with the expected output from the CSV, prints PASS or FAIL per case,
and ends with `ALL 16 TESTS PASSED`. I also checked the design on its own
with `iverilog -Wall`, and it compiles with no warnings.

## Validation highlights

- T08, normal input: enabled with both inputs high and no reset. Expected 1, observed 1.
- T01, empty input: everything low. Expected 0, observed 0.
- T16, constraint violation: reset high while enable and both inputs are
  high, so reset has to win. Expected 0, observed 0.
- T04: both inputs high but the controller is disabled. Expected 0, observed 0.

The full table is in `evidence/validation.csv`.

## Assumptions and decisions

1. The supplied data is a complete 4-input truth table with no clock column,
   so I implemented the controller as combinational logic rather than adding
   a clock the data does not describe. Task 3 (testbench simulation) and
   Task 4 (timing) can build on this module if a registered version is needed.
2. Reset is active high, because every row with reset=1 expects 0, including
   T16 where all other inputs are high.
3. Enable is active high for the same reason: T04 has both inputs high but
   enable=0, and the expected output is 0.
4. I used only the supplied synthetic practice data. I did not need any
   extra inputs, so there are no invented datasets in this repository.

## Limitations

- This is a simulated practice design, not a real client controller. It has
  no clock, no state, and no timing constraints, so it says nothing about
  setup time, propagation delay on real hardware, or power.
- Inputs are single bits. A real controller would usually carry wider buses,
  handshaking, and error states.
- Validation is exhaustive for the 4 inputs (all 16 combinations), which is
  complete for this module, but it does not test glitches during input
  transitions or unknown (X) inputs at power-up.
