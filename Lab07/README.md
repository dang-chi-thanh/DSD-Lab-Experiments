# Lab07 — Design of a Pipelined MIPS Processor on an FPGA Kit

**Status:** Completed (simulation Ex 1–13, board Ex 1–4 and 13) · **Report:** [PDF](report/DSD_Lab7_Pipelined_MIPS_FPGA_DangChiThanh.pdf) · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog 12, Verilator 5.044 (EDA Playground)

## 1. Objectives

- Build the five-stage pipelined MIPS processor (Harris & Harris, DDCA 7.5) from tested building blocks.
- Assemble the datapath one stage at a time (Fetch → Decode → Execute → Memory/Writeback) and check every cycle against a reference model.
- Add the hazard unit in three steps: forwarding, load-use stall, branches and jumps resolved in Decode.
- Verify the complete processor with a regression of directed programs, fault injection and lint, and extend it with `bne`.
- Run the processor on the FPGA kit in step and run mode and observe the pipeline (PC, instruction, hazard signals) on the display and LEDs.

## 2. Design specifications

- 32-bit MIPS, 5 stages (F, D, E, M, W): `add`, `sub`, `and`, `or`, `slt`, `lw`, `sw`, `beq`, `addi`, `j`; Lab Exercise 12 adds **`bne`** (op `000101`).
- Separate instruction and data memories (64 words each); register file written on the falling edge, read combinationally.
- Hazard unit: ForwardAE/BE (Memory has priority over Writeback, `$0` never forwarded), ForwardAD/BD, `lwstall`, `branchstall` → StallF, StallD, FlushE; FlushD for taken branches and jumps.
- `mipstest.asm`: 17 instructions, 25 cycles, 2 stalls, 2 flushes, CPI 1.47 (including the pipeline fill).

| Ex | Content | Ex | Content |
|---|---|---|---|
| 1 | pipeline registers flopr, flopenr, floprc, flopenrc | 8 | Memory and Writeback stages (programs without hazards) |
| 2 | mux2/mux3, adder, sl2, signext, eqcmp | 9 | forwarding |
| 3 | ALU (slt with overflow), register file (write first half, read second half) | 10 | load-use stall |
| 4 | pipelined control unit (main/ALU decoder, control registers) | 11 | branches and jumps in Decode: the complete processor |
| 5 | Fetch stage | 12 | verification: regression, fault injection F1–F9, lint; exercises: own test, fault F10, `bne` |
| 6 | Decode stage | 13 | processor on the DE2 (step / run mode) |
| 7 | Execute stage and control unit | | |

Board controls (Ex 13): KEY0 = reset, KEY1 = step, SW9 = run (≈ 3 Hz), SW7–5 = sel (PCF, InstrD, ALUOutM, R[addr], Mem[addr×4], cycles), SW4–0 = addr; HEX7–0 = 32-bit value; LEDR0 StallD, LEDR1 FlushE, LEDR2 FlushD, LEDR3 ForwardAD|BD, LEDR7 CPU clock, LEDR8 MemWrite, LEDR9 done; LEDG3–2 ForwardAE, LEDG1–0 ForwardBE.

## 3. Design methodology

1. Write each building block and prove it with a self-checking testbench (Ex 1–4); write the expected values (Home Exercise) before simulating.
2. Add one stage at a time (Ex 5–8). `prog/mipsgold.py` (reference model) assembles the program and writes the expected value of every cycle / every register write and store; the testbench compares cycle by cycle.
3. Add the hazard unit in three steps (Ex 9–11); after each step the programs that need the new logic pass and the next ones still fail, as predicted.
4. For every exercise one deliberate design error (Procedure experiment) shows which check catches it.
5. Verify the whole processor (Ex 12): 7 directed programs, fault injection, lint; then my own test program and the `bne` extension with a complete regression.
6. Simulate the board wrapper (`tb_cpu_board`) and implement it on the DE2 (Ex 13).

## 4. Source code description

| Folder | Content |
|---|---|
| `src/rtl/` | final design: `flopr`, `flopenr`, `floprc`, `flopenrc`, `mux2`, `mux3`, `adder`, `sl2`, `signext`, `eqcmp`, `alu`, `regfile`, `maindec`, `aludec`, `controller`, `hazard`, `datapath`, `mips`, `imem`, `dmem`, `top` |
| `src/steps/` | intermediate designs: `lab05_fetch`, `lab06_decode`, `lab07_execute`, `lab08_memwb`, `lab09_forward`, `lab10_stall` |
| `src/prog/` | test programs (`mipstest`, `decode`, `nohazard`, `forward`, `loaduse`, `t1`–`t4`), reference model `mipsgold.py`, `stage_expect.py` |
| `src/fpga/` | board files of the code pack: `cpu_board.v`, debug CPU (`mips_dbg`, `datapath_dbg`, `regfile_dbg`, `dmem_dbg`), `lab_demos.v` (FPGA parts of Ex 1–4), `debounce.v`, `hex7seg.v`, DE10-Lite / Basys 3 tops |
| `src/fpga_de2/` | my DE2 version: `top_de2.v` (Ex 13), `top_de2_lab.v` (Ex 1–4, `parameter LAB`), `imem_q9.v` (literal `$readmemh` file name), and the changed `cpu_board.v`, `regfile_dbg.v`, `dmem_dbg.v` (see section 8) |
| `src/quartus/` | `quartus_cpu` (Ex 13, top `top_de2`, `mipstest.hex`) and `quartus_lab` (Ex 1–4) – EP2C35F672C6, DE2 pins |
| `src/ext/` | `mut/`: the modified modules of the Procedure experiments; `sum10.asm` (Ex 11), `t5_mine.asm` (Ex 12, Exercise 1), `t6_bne.asm` (Exercise 3) |
| `src/ext_bne/` | `maindec.v`, `controller.v` with `bne` |
| `testbench/` | testbenches of the code pack (`tb_flops`, `tb_mux`, `tb_misc`, `tb_alu`, `tb_regfile`, `tb_decoders`, `tb_controller`, `tb_lab05`–`07`, `tb_lab`, `tb_hazard`, `testbench`, `tb_cpu_board`); `ext_bne/tb_bne.v` |
| `simulation/` | `run_lab.sh` (repository layout), `code_pack/` (original `run_lab.sh`, `lab12_faults.sh`), `eda_playground/` (scripts used on EDA Playground), `logs/` |

## 5. Simulation procedure

From the `Lab07` folder (Icarus Verilog + Python 3; Verilator for the lint):

```sh
sh simulation/run_lab.sh 1      # ./run_lab.sh 1 of the code pack + the experiment of the Procedure (1..13)
sh simulation/run_lab.sh 12     # fault injection F1-F9, Exercises 1-2 (t5_mine, F10)
sh simulation/run_lab.sh bne    # Exercise 3: bne unit test + regression of 10 programs
sh simulation/run_lab.sh lint   # verilator --lint-only -Wall on the four top levels
```

`run_lab.sh` builds the folder layout of the code pack in `simulation/out/lab` and runs there. The results below were produced on EDA Playground; the tree built by `run_lab.sh` is identical (`diff -r`) to the tree used there.

## 6. Simulation results

- **Ex 1–11:** every testbench PASS; the stage tables (Ex 5–7) and the traces (Ex 8–11) equal my Home Exercise tables. `mipstest`, `forward`, `loaduse`, `t1`–`t4` PASS on the complete processor and the book testbench prints "Simulation succeeded".
- **Procedure experiments** (one design error each, [logs](simulation/logs)): clear before enable in `flopenrc` → only "stall+clr" fails; zero-extension → backward branch targets off by 0x40000; slt without overflow correction → 67 of 2007 vectors (all slt) fail; rd/rt swapped → 9 rows fail; register file written with WriteRegE → first error in cycle 9; forwarding priority W before M → `$6 = 0x1E` instead of `0x1F`.
- **Own program** `sum10.asm` (Ex 11): 45 instructions, 69 cycles, 10 stalls, 10 flushes, Mem[80] = 55, PASS.
- **Ex 12:** fault injection identical to the manual (F1–F9); `t5_mine` detects F2 and F5; F10 is detected by `mipstest`, `t3`, `t4`; `bne`: `tb_bne` PASS and 10/10 programs PASS (`t6_bne`: 20 instructions, 34 cycles). Lint: Verilator 5.044 reports only PROCASSINIT (intended power-up values of FPGA registers); with `-Wno-PROCASSINIT` all four top levels have no warnings.
- **Ex 13:** `tb_cpu_board` PASS with the original and with my DE2 `cpu_board` (done after 23 steps, 26 cycles, Mem[84] = 7).

| Load-use stall (Ex 10) | Branches and jumps (Ex 11) |
|---|---|
| ![stall](evidence/ex10_2_wave_stall.png) | ![branch](evidence/ex11_2_wave_branch.png) |

![forwarding](evidence/ex09_2_wave_forward.png)
![fault injection](evidence/ex12_1_fault_injection.jpg)

*The waveforms are drawn from the VCD values printed in the logs (`vcdsel.py`), not GTKWave screenshots.*

## 7. Hardware implementation results

| Ex | Project | Result on the DE2 |
|---|---|---|
| 1 | `quartus_lab`, LAB = 1 | flopenrc on KEY1: 00, AA, AA (stall), 00 (flush), 3C, 3C (stall + clear: enable wins), 00 (async reset); 80 LEs, timing met |
| 2 | `quartus_lab`, LAB = 2 | mux3 / adder / eqcmp: 5303, 5305, 5308, 9912 (LED9 on), FF1E (LED9 on) |
| 3 | `quartus_lab`, LAB = 3 | ALU: 0005, 0000 (zero on), 0005, 0001 (slt), 0002 (and) |
| 4 | `quartus_lab`, LAB = 4 | control signals of all 10 instructions on LEDR9–0 and digits (add 0220 … j 9020) as in Tables 4.1/4.2 |
| 13 | `quartus_cpu` | step mode: all 26 rows of Table 13.3 (PCF, InstrD and the hazard LEDs) as in the simulation; done at press 23; Mem[84] = Mem[80] = 7, `$2…$7` = 7, C, 1, B, 0, 7, cycles = 0x1A; run mode: done at cycle 0x17 |

Synthesis (Quartus II 9.0, EP2C35F672C6): processor 4 719 LEs (14 %), 2 972 registers, 0 memory bits, Fmax 58.96 MHz for CLOCK_50.

![steps 0-12](evidence/ex13_2_board_step_press00-12.jpg)

| Registers and memory after the program | Run mode |
|---|---|
| ![regs](evidence/ex13_4_board_registers_memory.jpg) | ![run](evidence/ex13_5_board_run_done.jpg) |

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Handout written for the DE10-Lite / Basys 3 | DE2 tops `top_de2.v`, `top_de2_lab.v` with the DE2 pins; the 8 digits show all 32 bits (no SW8), forwarding on LEDG3–0 |
| Quartus II 9.0: `$readmemh` with a parameter file name (error 10853) | `fpga_de2/imem_q9.v` with the literal `mipstest.hex` (padded to 64 words) |
| Board showed Mem[84] = 5 instead of 7 | Quartus had turned the register file into a dual-clock M4K RAM (4096 memory bits) with a registered read, so the write-first-half / read-second-half of the same cycle was lost. Fix: `(* ramstyle = "logic" *)` on `regfile_dbg`, `dmem_dbg`, `imem_q9` and `AUTO_RAM_RECOGNITION` / `AUTO_ROM_RECOGNITION OFF` → 0 memory bits |
| Step mode sometimes skipped or repeated a cycle (beq taken wrongly, done never on) | hold violation on the debounced step that drives the CPU clock; `cpu_board.v` now samples `step` and `div[DIV]` on the falling edge of CLOCK_50 before the clock mux, plus `OPTIMIZE_HOLD_TIMING "ALL PATHS"`; all later step/run videos correct |
| "Met timing requirements: No" | 2 hold paths of −0.005 ns (done → done, cycles[0] → cycles[0]) launched and latched through different inputs of the clock mux, which are never active together – an artifact of the generated clock; the clean fix is one board clock with a clock enable (Ex 13, Check question 2) |
| No local simulator | EDA Playground with "Use run.bash"; uploads limited to ≈ 60 KB → code pack as a base64 `tar.xz` plus two shell archives; CR LF removed; read-only files made writable for `lab12_faults.sh` |
| Verilator 5.044 is newer than the manual's | new warning class PROCASSINIT for the intended initial values of FPGA registers; documented and switched off with `-Wno-PROCASSINIT` |

## 9. Conclusion

The pipelined MIPS processor was built from blocks that were each proven by self-checking tests, assembled one stage at a time and compared cycle by cycle with a reference model, and completed with a hazard unit added in three steps (forwarding, load-use stall, branches in Decode). The complete processor passes all directed programs; the fault-injection results show which program detects which hazard error and why a single test program is not enough (mipstest alone misses 5 of 9 faults). My own test closed the gap for F2/F5, and `bne` was added with two lines of logic and verified by a full regression. On the DE2 the processor behaved exactly like the simulation in step and run mode once two FPGA-specific problems were solved: memory inference that changed the register-file timing, and a hold problem on a generated clock – both reminders that the synthesized hardware must be checked against the RTL, and that a clock enable is the safer design.
