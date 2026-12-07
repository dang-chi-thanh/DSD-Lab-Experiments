# Lab06 simulation logs

All runs: EDA Playground (Icarus Verilog 12.0, Verilator 5.044, Yosys 0.37/0.38), 7 Dec 2026, scripts in `../eda_playground/`.

| File | Content |
|---|---|
| `run_all.log` | `edap.sh all` = `run_lab.sh all`: the 19 testbenches of Lab Exercises 1–11, all PASS. The output was byte-identical to the reference log of the code pack (24 572 characters, same hash). |
| `lab12_jal.log` | Lab Exercise 12 (jal): golden model, unit tests, `tb_top +cov` on the jal program and on the old programs, three injected bugs, FPGA wrapper. |
| `lint.log` | `verilator --lint-only -Wall`: original CPU, jal CPU, jal CPU in the FPGA wrapper. |
| `exercises.log` | the experiments asked in the "Exercises" of Lab Exercises 1–10 (mutations and small changes, `extras.txt`). |
| `yosys_sl2.log` | Yosys synthesis of `sl2` (Lab Exercise 1, Exercise 3): 0 cells. |

The logs were copied from the EDA Playground log window (spaces may be collapsed; in `lint.log` the "note / Perhaps should initialize" lines of each warning are shortened).
