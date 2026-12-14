# Lab07 simulation logs

All runs: EDA Playground, 14 Dec 2026 (Icarus Verilog 12.0; Verilator v5.044 for `ex12_lint.log`), scripts in `../eda_playground/`.

| File | Content |
|---|---|
| `ex01.log` … `ex11.log` | `edap7.sh N`: `./run_lab.sh N` (all PASS), the VCD table of the exercise and the experiment of the Procedure (mutant → which checks fail) |
| `ex12.log` | `./run_lab.sh 12` (fault injection F1–F9, identical to the manual) and `ext/lab12_ext.sh` (Exercises 1–2: `t5_mine` and fault F10) |
| `ex12_bne.log` | Exercise 3: `tb_bne` and the regression of 10 programs on the processor with `bne` |
| `ex12_lint.log` | lint with the options of `run_lab.sh 12`, then with `-Wno-PROCASSINIT`: no warnings for all four top levels |
| `ex13.log` | `tb_cpu_board` with the original `cpu_board.v` and with my DE2 `cpu_board.v` |

The logs were copied from the EDA Playground log window (spaces may be collapsed). In some files repeated lines are shortened (`...`) and only the rising-edge rows of a VCD table are kept; the screenshots in `../../evidence/exNN_1_sim_log.jpg` show the complete output.
