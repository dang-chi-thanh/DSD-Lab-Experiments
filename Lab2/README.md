# Lab 2 — Combinational and Sequential Building Blocks

Board: Terasic DE2 (Cyclone II EP2C35F672C6) · Quartus II 9.0 · [Report (PDF)](report/DSD_Lab2_DangChiThanh_EEEEIU23023.pdf)

## Experiments

| Ex | Design | Top-level entity | Result |
|----|--------|------------------|--------|
| 1 | `hex7seg` decoder (active-low) and 8-digit display: SW15–0 on HEX3–0, student ID on HEX7–4, SW17 blanks the switch digits | `lab2_ex1` | 56 LEs, 0 registers, no latch |
| 2 | 4-bit ALU (ADD, SUB, AND, OR, XOR, NOT, SHL, SHR) with Z, C, V, N flags | `lab2_ex2` | 2048 vectors in simulation, 0 errors |
| 3 | Gated D latch vs. D flip-flop, asynchronous vs. synchronous reset, register with load enable (KEY0 = manual clock) | `lab2_ex3` | latch warning only for the intended latch |
| 4 | Clock-enable (`tick_gen`) generator, BCD counters, MM:SS stopwatch on one 50 MHz clock | `lab2_ex4` | 140 LEs, 59 registers, Fmax = 228.21 MHz |
| 5 | Shift registers: "Knight Rider" light bar and 8-bit LFSR x⁸ + x⁶ + x⁵ + x⁴ + 1 | `lab2_ex5` | 217 LEs, 108 registers, Fmax = 240.67 MHz, LFSR period 255 |
| 6 | Mixed language: Experiment 4 stopwatch with VHDL counters (`bcd_counter_vhd`) | `lab2_ex6` | 139 LEs, 58 registers, Fmax = 253.04 MHz |

## Build (Quartus II 9.0)

1. Open `quartus/lab2.qpf`. All six experiments are in one project.
2. *Assignments → Settings → General*: set the top-level entity to `lab2_exN` (Ex5 is currently selected).
3. *Processing → Start Compilation*, then program the DE2 with *Tools → Programmer*.

Ex2–Ex6 reuse `hex7seg` from `lab2_ex1.v`; Ex5 and Ex6 also reuse `tick_gen` from `lab2_ex4.v`. Keep all files in the project.

## Simulation

```sh
cd sim
iverilog -g2012 -s tb_lab2 -o tb_lab2.vvp ../quartus/lab2_ex1.v ../quartus/lab2_ex2.v \
         ../quartus/lab2_ex3.v ../quartus/lab2_ex4.v ../quartus/lab2_ex5.v tb_lab2.v
vvp tb_lab2.vvp            # RESULT: 0 errors -> PASS
```

- `tb_bcd_vhd.vhd` tests the VHDL counter of Ex6 (GHDL or EDA Playground).
- `tb_ex2.v` … `tb_ex5.v` are the single-experiment testbenches.
- The logs of the runs used in the report are in `sim/*_log.txt`.

| Verilog testbench | VHDL testbench |
|---|---|
| ![tb_lab2](images/sim_v.png) | ![tb_bcd_vhd](images/sim_vhd.png) |

## Board photos

| Ex1 — hex display | Ex2 — ALU |
|---|---|
| ![Ex1](images/ex1_photos.jpg) | ![Ex2](images/ex2_photos.jpg) |
| **Ex3 — latch / flip-flop** | **Ex4 — stopwatch** |
| ![Ex3](images/ex3_photos.jpg) | ![Ex4](images/ex4_photos.jpg) |
| **Ex5 — Knight Rider / LFSR** | **Ex6 — VHDL counters** |
| ![Ex5](images/ex5_photos.jpg) | ![Ex6](images/ex6_photos.jpg) |

Timing of Ex4 and the RTL view of Ex6:

![Ex4 Fmax](images/ex4_fmax.png)
![Ex6 RTL viewer](images/ex6_rtl.png)
