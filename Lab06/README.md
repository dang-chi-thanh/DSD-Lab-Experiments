# Lab06 — Design of a Multicycle MIPS Microprocessor on an FPGA Kit

**Status:** Completed (simulation Ex 0–12, board Ex 0–5, 9, 11, 12) · **Report:** [PDF](report/DSD_Lab6_Multicycle_MIPS_FPGA_DangChiThanh.pdf) · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog 12, Verilator 5.044, Yosys (EDA Playground)

## 1. Objectives

- Build the multicycle MIPS processor (DDCA ch. 7.4) from tested building blocks with one unified instruction/data memory.
- Grow the datapath step by step (fetch → R-type/`addi` → `lw`/`sw` → `beq`/`j`) with the testbench playing the controller.
- Design the main controller as a Moore FSM, integrate the processor and compare it cycle by cycle with a golden model.
- Run the processor on the FPGA kit (step and run mode) and extend it with a new instruction in the final project.

## 2. Design specifications

- 32-bit multicycle MIPS: `add`, `sub`, `and`, `or`, `slt`, `lw`, `sw`, `beq`, `addi`, `j`; Lab Exercise 12 adds **`jal`** (op `000011`, `R[31] ← PC + 4`, 3 cycles).
- One memory of 64 words for instructions and data; non-architectural registers IR, Data, A, B, ALUOut; 4-bit state register (S0–S11, S12 for `jal`).
- CPI of the typical program: 62 cycles / 16 instructions = 3.875.

| Ex | Content | Ex | Content |
|---|---|---|---|
| 0 | tools, hex7seg, debouncer, `lab_demos` LAB = 0 | 7 | datapath 2: R-type and `addi` |
| 1 | mux2/3/4, signext, sl2 (exhaustive tests) | 8 | datapath 3: `lw`/`sw`, then `beq`/`j` |
| 2 | flopr, flopenr | 9 | main FSM and controller |
| 3 | ALU and ALU decoder (slt with overflow) | 10 | complete processor, golden model, coverage, bug injection |
| 4 | register file | 11 | processor on the DE2 (step / run mode, display of PC, IR, registers, memory) |
| 5 | unified memory, golden model `asm.py` | 12 | project: `jal`, lint, assertions, coverage, mutation testing |
| 6 | datapath 1: fetch path | | |

Board controls (Ex 11/12): KEY0 = reset, KEY1 = step, SW9 = run, SW7–5 = display select (PC, IR, ALUOut, R[addr], Mem[addr], cycles, Adr, WriteData), SW4–0 = addr; HEX7–0 = 32-bit value, LEDR3–0 = FSM state, LEDR7 = CPU clock, LEDR8 = MemWrite, LEDR9 = done (7 written to address 84).

## 3. Design methodology

1. Write each block and prove it with a self-checking (mostly exhaustive) testbench (Ex 1–5).
2. Grow the datapath; the testbench applies the control word of every FSM state (`ctrl_words.vh`) and compares the registers with the golden model (Ex 6–8).
3. Write the FSM from the state-output and next-state tables (Ex 9) and integrate (Ex 10): `tb_top` checks the PC at every fetch, every register/memory write and the cycles of every instruction against `asm.py`; `mips_monitor` adds assertions and FSM coverage.
4. Simulate the board wrapper with small dividers, then implement it on the DE2 (Ex 11).
5. Extension `jal` (Ex 12): datapath + FSM tables → Verilog → lint → unit tests → golden model → `tb_top +cov` (new and old programs) → three injected bugs → board.

## 4. Source code description

| Folder | Content |
|---|---|
| `src/rtl/` | blocks (`mux2/3/4`, `signext`, `sl2`, `flopr`, `flopenr`, `alu`, `aludec`, `regfile`, `mem`), datapath stages `dp_fetch`, `dp_rtype`, `dp_mem`, complete `datapath`, `maindec`, `controller`, `mips`, `top` |
| `src/fpga/` | `lab_demos.v` (FPGA parts of Ex 0–5, 9), `cpu_board.v` + debug CPU (`mips_dbg`, `datapath_dbg`, `regfile_dbg`, `mem_dbg`), `debounce.v`, `hex7seg.v` |
| `src/fpga_de2/` | DE2 tops `top_de2_115_lab.v`, `top_de2_115.v` (same port names on the DE2) and the Quartus II 9.0 memories `mem_q9.v`, `mem_dbg_q9.v` (literal `$readmemh` file name) |
| `src/prog/` | golden model `asm.py`, programs (`memfile`, `rtype`, `memtest`, `fpga`, `myprog`) and their assembled folders |
| `src/bug/` | injected bugs of Ex 10 |
| `src/exercises/` | one-hot `maindec` (Ex 9, Exercise 2), `myprog.asm` (Ex 10, Exercise 2) |
| `src/ext_jal/` | Ex 12: `rtl/` (`maindec`, `controller`, `datapath`, `mips` with `jal`), `fpga/` (debug CPU with `jal`), `bug/` (3 mutants), `prog/` (`asm.py` with `jal`, `jal_test.asm`) |
| `src/quartus/` | `quartus_lab` (top `top_de2_115_lab`, choose `parameter LAB`), `quartus_cpu` (Ex 11), `quartus_jal` (Ex 12) – EP2C35F672C6, DE2 pins, `memfile.dat` |
| `testbench/` | one testbench per module / exercise, `ctrl_words.vh`, `mips_monitor.v`, `alu.tv`; `testbench/ext_jal/` for Ex 12 |
| `simulation/` | `run_lab.sh`, `logs/`, `eda_playground/` (scripts used on EDA Playground) |

## 5. Simulation procedure

From the `Lab06` folder (Icarus Verilog + Python 3):

```sh
sh simulation/run_lab.sh all     # Ex 1-11: 19 testbenches, output identical to simulation/logs/run_all.log
sh simulation/run_lab.sh 7       # one exercise
sh simulation/run_lab.sh 12      # Ex 12: jal
```

Simulations run in `src/sim/` (the testbenches open `../prog/...`); VCD files appear there. The results were produced on EDA Playground (scripts in `simulation/eda_playground/`); `run_lab.sh` in this repository layout was checked there too – its `all` output is byte-identical to `logs/run_all.log`.

## 6. Simulation results

- **Ex 1–11:** all 19 testbenches PASS ([run_all.log](simulation/logs/run_all.log)); `tb_top +cov`: 16 instructions, 62 cycles, CPI 3.875, 12/12 states and 17/17 transitions covered, no assertion.
- **Injected bugs (Ex 10):** `maindec_bug1` (S8 PCSrc = 00) → first error at instruction 9; `datapath_bug2` (IR without enable) → the monitor assertion fires first.
- **Exercises:** the mutations and small changes asked in every exercise ([exercises.log](simulation/logs/exercises.log)), e.g. mutant M7 of the ALU is killed by 5 slt-overflow vectors, a one-hot FSM passes all tests, a new loop program runs with CPI 3.62.
- **Ex 12 (`jal`):** lint 0 warnings ([lint.log](simulation/logs/lint.log)); `jal_test` PASS with S12 visited, the old programs still PASS; each of the 3 injected bugs is found by at least two checks ([lab12_jal.log](simulation/logs/lab12_jal.log)).

| Fetch (Ex 6) | End of the program (Ex 10) |
|---|---|
| ![fetch](evidence/ex06_2_wave_fetch.jpg) | ![end](evidence/ex10_3_wave_end_of_program.jpg) |

![jal design](evidence/ex12_1_jal_design.png)
![jal waveform](evidence/ex12_3_wave_jal.jpg)

## 7. Hardware implementation results

All board tests were run on the DE2; every row of the test tables has a photo (and the run-mode videos) in the lab report.

| Ex | Project | Result on the DE2 |
|---|---|---|
| 0 | `quartus_lab`, LAB = 0 | switches → LEDs and digits (`02A5` for `10 1010 0101`); 17 LEs, timing met, no latch |
| 1–5 | `quartus_lab`, LAB = 1…5 | mux4, flopenr (hold with en = 0), 4-bit ALU (Zero on LEDR9), register file write / read back, memory browser (`10A7` = upper half of `beq`): all rows as expected |
| 9 | `quartus_lab`, LAB = 9 | FSM on KEY1: lw S0 S1 S2 S3 S4 S0, beq S8, j S11 with the outputs of the state-output table |
| 11 | `quartus_cpu` | step mode: all 17 rows of Test 1 (state, PC, IR) and R[2] = 5, R[3] = C, R[7] = 3, R[4] = 7; run mode: done after **62 cycles** (`0000003E`), R[2] = R[7] = Mem[80] = Mem[84] = 7, R[5] = B; Exercise 2 (`memtest`): Mem[80] = C, Mem[84] = 7, Mem[88] = 5 |
| 12 | `quartus_jal` | `jal_test`: new state **S12** (LEDR3–2), PC = `0000000C` and R[31] = 8 after the first `jal`; run: done after **50 cycles** (`00000032`), R[31] = `28`, R[7] = 7, R[2] = 2, Mem[80] = 8, Mem[84] = 7 |

Synthesis (Quartus II 9.0, EP2C35F672C6): CPU 4 896 LEs (15 %), 3 440 registers, Fmax 66.8 MHz for CLOCK_50; CPU with `jal` 4 885 LEs, 3 440 registers.

| Step mode, Ex 11 | Run mode finished, Ex 11 |
|---|---|
| ![step](evidence/ex11_3_board_step_mode.jpg) | ![run](evidence/ex11_4_board_run_done.jpg) |

![jal on the board](evidence/ex12_5_board_jal.jpg)

*Ex 12: S12 after press 6, PC = 0x0C after press 7, R[31] = 0x28 and the cycle counter at 50 when done turns on.*

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Handout written for the DE2-115 / DE10-Lite | DE2 projects created with the DE2 pin file (Cyclone II EP2C35F672C6); the top-level port names are the same |
| Quartus II 9.0: `$readmemh` with a parameter file name (error 10853) | `fpga_de2/mem_q9.v`, `mem_dbg_q9.v` with a literal `memfile.dat` in each project folder |
| No local simulator for this lab | EDA Playground with "Use run.bash": the code pack uploaded as two shell archives (< 100 000 characters each, CR LF removed before unpacking) |
| `tb_mux4` and `tb_regfile` have no `$dumpfile` | a small `dumper` module compiled together with the testbench (a window of the exhaustive mux4 test) |
| Verilator PROCASSINIT warnings in the board wrapper | in the unchanged `cpu_board.v` / `debounce.v`: intentional power-up values of FPGA registers, documented |
| Quartus: "Met timing requirements: No" for the CPU | 5 hold paths on the register `done` (slack −0.056 ns), caused by the clock `cpu_clk` generated from KEY1 / the divider; no effect at a step or 3 Hz clock. The clean fix is one board clock with a clock enable (Ex 11, Exercise 3) |
| Photos taken with the board rotated | the evidence images were rotated and cropped; the values were checked against the test tables row by row |

## 9. Conclusion

The multicycle MIPS processor was built from blocks that were each proven by self-checking testbenches, grown stage by stage with the testbench as the controller, and finished with a Moore FSM controller. The complete processor matches the golden model in every write and every cycle (62 cycles, CPI 3.875, full FSM coverage), and the same behaviour was seen on the DE2 in step and run mode. The `jal` extension needed one new state (S12) and two 3-input multiplexers; it passed lint, unit tests, the directed program, the old programs and the bug-injection checks, and ran on the board in 50 cycles exactly as predicted. The main lessons: a testbench that plays the controller makes each datapath stage easy to debug, an independent golden model and protocol assertions find bugs at their first effect, and a generated clock works for a slow demonstration but should be replaced by a clock enable in a real design.
