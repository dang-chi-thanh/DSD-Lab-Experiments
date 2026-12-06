# Lab02 — Arithmetic, Display and Sequential Building Blocks in FPGA using Verilog and VHDL

**Status:** Completed · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog / EDA Playground · **Report:** [PDF](report/DSD_Lab2_DangChiThanh_EEEEIU23023.pdf)

## 1. Objectives

- Build reusable blocks: a hex-to-7-segment decoder and a 4-bit ALU with status flags.
- Understand storage elements: latch vs. flip-flop, asynchronous vs. synchronous reset, register with enable.
- Use one 50 MHz clock with clock enables for counters, a stopwatch and shift registers.
- Combine Verilog and VHDL in one Quartus project.
- Read the Quartus reports: resources (Flow Summary), latch warnings and Fmax.

## 2. Design specifications

| Ex | Design | Top level | Board I/O |
|---|---|---|---|
| 1 | `hex7seg` (active low) + 8-digit display | `lab2_ex1` | SW15–0 on HEX3–0, student ID on HEX7–4, SW17 blanks the switch digits |
| 2 | 4-bit ALU: ADD, SUB, AND, OR, XOR, NOT, SHL, SHR with Z, C, V, N flags | `lab2_ex2` | A = SW3–0, B = SW7–4, op = SW10–8; HEX6 = A, HEX4 = B, HEX2 = op, HEX0 = Y; LEDG3–0 = {N, V, C, Z} |
| 3 | Gated D latch, D flip-flops (async / sync reset), register with load enable | `lab2_ex3` | SW0 = d, SW1 = latch gate, SW2 = enable, KEY0 = manual clock |
| 4 | `tick_gen` clock enable, BCD counters, MM:SS stopwatch | `lab2_ex4` | SW0 = run/stop, KEY0 = clear, KEY3 = reset, SW17 = fast mode; MM:SS on HEX3–0, ID on HEX7–4 |
| 5 | Knight Rider light bar, 8-bit LFSR x⁸ + x⁶ + x⁵ + x⁴ + 1 | `lab2_ex5` | SW1–0 = speed (2/5/10/20 Hz), SW2 = LFSR run, SW17–10 = seed, KEY1 = load seed; LEDR = light bar, HEX1–0 = LFSR |
| 6 | Stopwatch of Ex4 with VHDL counters (`bcd_counter_vhd`) | `lab2_ex6` | as Ex4 |

## 3. Design methodology

- Combinational blocks in `always @(*)` with a default assignment for every output (no inferred latches).
- One clock (`CLOCK_50`) for every flip-flop; slow events are one-clock enables from `tick_gen`, never divided or gated clocks.
- Counters cascade through carry signals `co = en & (q == MAX)`.
- Each design is first simulated with a scaled clock (`CLK_HZ = 1000`) and then compiled for the board.

## 4. Source code description

| File | Content |
|---|---|
| `src/lab2_ex1.v` | `hex7seg` decoder and Ex1 top level (reused by every later experiment) |
| `src/lab2_ex2.v` | `alu4` with flags and Ex2 top level |
| `src/lab2_ex3.v` | latch, flip-flops with async/sync reset, `regN` with enable |
| `src/lab2_ex4.v` | `tick_gen`, `bcd_counter`, stopwatch |
| `src/lab2_ex5.v` | `knight_rider`, `lfsr8` |
| `src/lab2_ex6.v`, `src/bcd_counter_vhd.vhd` | Verilog top level with the VHDL counter |
| `src/lab2.qpf`, `src/lab2.qsf` | Quartus project, DE2 pin assignments (set the top-level entity to `lab2_exN`) |
| `testbench/tb_lab2.v` | self-checking testbench for Ex1–Ex5 |
| `testbench/tb_bcd_vhd.vhd` | VHDL testbench for the Ex6 counter |
| `testbench/tb_ex2.v` … `tb_ex5.v` | single-experiment testbenches |

## 5. Simulation procedure

From the `Lab02` folder (Icarus Verilog, or the same files on EDA Playground):

```sh
iverilog -g2012 -s tb_lab2 -o tb_lab2.vvp src/lab2_ex1.v src/lab2_ex2.v src/lab2_ex3.v \
         src/lab2_ex4.v src/lab2_ex5.v testbench/tb_lab2.v
vvp tb_lab2.vvp
```

`tb_bcd_vhd.vhd` is run with a VHDL simulator (GHDL / EDA Playground) together with `src/bcd_counter_vhd.vhd`.

## 6. Simulation results

- `tb_lab2.v`: 16 decoder patterns, 2048 ALU vectors, storage checks, stopwatch 01:15 after 75 s, LFSR period 255, Knight Rider → **0 errors → PASS** ([log](simulation/tb_lab2_log.txt)).
- `tb_bcd_vhd.vhd`: **0 errors → PASS** ([log](simulation/tb_bcd_vhd_log.txt)).

| Verilog testbench | VHDL testbench |
|---|---|
| ![tb_lab2](simulation/sim_v.png) | ![tb_bcd_vhd](simulation/sim_vhd.png) |

## 7. Hardware implementation results

| Ex | Logic elements | Registers | Fmax (Classic Timing Analyzer) |
|---|---|---|---|
| 1 | 56 | 0 | combinational |
| 4 | 140 | 59 | 228.21 MHz |
| 5 | 217 | 108 | 240.67 MHz |
| 6 | 139 | 58 | 253.04 MHz |

Every experiment was programmed and tested on the DE2; the stopwatch measured 00:01 → 01:00 in 59.0 s on video. Flow Summaries, timing and RTL viewer: [`evidence/`](evidence).

| Ex1 | Ex2 | Ex3 |
|---|---|---|
| ![Ex1](evidence/ex1_photos.jpg) | ![Ex2](evidence/ex2_photos.jpg) | ![Ex3](evidence/ex3_photos.jpg) |
| **Ex4** | **Ex5** | **Ex6** |
| ![Ex4](evidence/ex4_photos.jpg) | ![Ex5](evidence/ex5_photos.jpg) | ![Ex6](evidence/ex6_photos.jpg) |

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Removing the default assignments in `hex7seg` made Quartus infer latches (warning 10240) | keep a default line so every output is assigned in every path ([with](evidence/ex1_msg_latch.png) / [without](evidence/ex1_msg_nolatch.png) latch) |
| Ex3 latch warning | intended: the gated D latch is part of the experiment ([message](evidence/ex3_msg_latch.png)) |
| The handout targets the DE2-115 (Cyclone IV) | same port names on the DE2; device EP2C35F672C6 and the DE2 pin file |
| Quartus II 9.0 has no TimeQuest "Slow 85C" model | Fmax read from the Classic Timing Analyzer |
| 50 MHz counters are too slow to simulate | simulate with `CLK_HZ = 1000`, synthesize with 50 000 000 |

## 9. Conclusion

All six experiments worked on the DE2 and the testbenches pass with 0 errors on the same source code. Simulation checked the logic exhaustively; the board showed real time, real push-buttons and the synthesis results (latches, resources, Fmax far above 50 MHz). The main lessons: assign every output in every path, use one clock with clock enables, never gate a clock, and release resets synchronously. Verilog and VHDL descriptions of the same counter gave the same hardware.
