# Lab03 — Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA using Verilog and VHDL

**Status:** Completed · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog / EDA Playground · **Report:** [PDF](report/DSD_Lab3_DangChiThanh_EEEEIU23023.pdf)

## 1. Objectives

- Condition asynchronous inputs: synchronizer and edge detector ("one press = one pulse").
- Design Moore and Mealy FSMs in the three-block style (state register, next-state logic, output logic), in Verilog and VHDL.
- Split a design into a controller (FSM) and a datapath (timer, registers).
- Describe ROM and RAM so that Quartus maps them into embedded memory, and use them in a system.
- Read the State Machine Viewer, RAM Summary and Fmax reports.

## 2. Design specifications

| Ex | Design | Top level | Board I/O |
|---|---|---|---|
| 1 | `key_pulse`: 2-FF synchronizer + edge detector, compared with level counting | `lab3_ex1` | KEY1 counted twice: presses on HEX1–0, clock-level count on HEX7–4; KEY0 clear, KEY3 reset |
| 2 | Overlapping "1011" detector: Moore (Verilog and VHDL) and Mealy side by side | `lab3_ex2` | SW0 = bit, KEY1 = enter bit; HEX0 = Moore state, HEX2 = Mealy state, HEX5–4 = detections; LEDG0/1 = z |
| 3 | Traffic light: 6-state Moore controller + down-counting timer, pedestrian request, fast mode | `lab3_ex3` | KEY1 = pedestrian, SW17 = fast ×10; NS lamps LEDR17/LEDR16/LEDG7, EW lamps LEDR1/LEDR0/LEDG0; HEX0 = seconds, HEX4 = state |
| 4 | ROM scroller: 28-character message, 56-bit shift register | `lab3_ex4` | SW1–0 = speed (1/2/4/8 char/s), SW2 = pause; text on HEX7–0, LEDR4–0 = ROM address |
| 5 | RAM pattern recorder/player: 16 × 8 RAM + controller FSM (REC / WRITE / PLAY) | `lab3_ex5` | SW7–0 = data, SW17 = record/play, KEY1 = store, KEY0 = clear; LEDR = word, HEX = data/address/length; LEDG = REC/PLAY/full |

## 3. Design methodology

- One 50 MHz clock; push-buttons go through `key_pulse`, slow events come from `tick_gen` clock enables.
- FSMs are written in three blocks with named states so Quartus recognizes them and chooses the encoding (one-hot in every experiment).
- Controller + datapath: the FSM decides *what* happens, counters and registers hold *how long* and *where*.
- Memories use the synchronous-read template so they can be mapped into M4K blocks.
- Every experiment is checked with the self-checking testbench before it is compiled for the board.

## 4. Source code description

Each experiment is a complete Quartus project in `src/ExN/`:

| Folder | Files | Content |
|---|---|---|
| `src/Ex1` | `lab3_ex1.v`, `key_pulse.v`, `lab3_common.v`, `lab03.qpf/.qsf` | synchronizer + edge detector demo |
| `src/Ex2` | `lab3_ex2.v`, `seq1011_moore_vhd.vhd`, … | Moore/Mealy "1011" detector, VHDL Moore machine |
| `src/Ex3` | `lab3_ex3.v`, … | `tl_fsm` controller, `tl_timer` datapath |
| `src/Ex4` | `lab3_ex4.v`, `lab3_common.v`, `lab3_ex4.qpf/.qsf` | `msg_rom` (synchronous ROM), `scroller` |
| `src/Ex5` | `lab3_ex5.v`, `key_pulse.v`, `lab3_common.v`, `lab3_ex5.qpf/.qsf` | `ram16x8`, `recorder` FSM |

`key_pulse.v` and `lab3_common.v` (`hex7seg`, `tick_gen`) are shared. The `.qsf` files hold the DE2 pin assignments.

## 5. Simulation procedure

`simulation/design.sv` contains all Lab 3 modules in one file (as used on EDA Playground). From the `Lab03` folder:

```sh
iverilog -g2012 -s tb_lab3 -o tb_lab3.vvp simulation/design.sv testbench/tb_lab3.v
vvp tb_lab3.vvp
```

## 6. Simulation results

`tb_lab3.v` checks all five experiments → **0 errors → PASS** ([full log](simulation/tb_lab3_log.txt)):
3 presses → 3 one-clock pulses; 3 detections in `10110111011` (Moore and Mealy); traffic cycle 8-2-1-8-2-1 s with no unsafe lamp state; "HELLO" scrolled at 1/2/4/8 characters/s; recorder play-back, clear and "memory full".

![tb_lab3 transcript](simulation/sim_log.png)

## 7. Hardware implementation results

| Ex | Logic elements | Registers | Memory bits | Fmax |
|---|---|---|---|---|
| 1 | 88 | 46 | 0 | 249.81 MHz |
| 2 | 53 | 28 | 0 | 344.71 MHz |
| 4 | 267 | 161 | 0 (ROM in logic) | 177.24 MHz |
| 5 | 122 | 46 | 128 (one M4K) | 235.07 MHz (limited by the M4K) |

State diagrams, State Machine Viewer, RAM Summary and Flow Summaries: [`evidence/`](evidence).

| Ex1 | Ex2 | Ex3 |
|---|---|---|
| ![Ex1](evidence/ex1_photos.jpg) | ![Ex2](evidence/ex2_photos.jpg) | ![Ex3](evidence/ex3_states.jpg) |
| **Ex3 pedestrian / fast mode** | **Ex4** | **Ex5** |
| ![Ex3 ped](evidence/ex3_ped.jpg) | ![Ex4](evidence/ex4_photos.jpg) | ![Ex5](evidence/ex5_photos.jpg) |

![Ex2: reset and the state after each of the 11 bits of the test table](evidence/ex2_bits.jpg)

| Ex5 memory full (len = 10, LEDG2 on, KEY1 ignored) | Ex5 State Machine Viewer (REC, WRITE, PLAY) |
|---|---|
| ![Ex5 full](evidence/ex5_full.jpg) | ![Ex5 SM](evidence/ex5_sm.png) |

| Moore "1011" | Mealy "1011" | Traffic light | Recorder |
|---|---|---|---|
| ![Moore](evidence/fsm_moore.png) | ![Mealy](evidence/fsm_mealy.png) | ![TL](evidence/fsm_tl.png) | ![Rec](evidence/fsm_rec.png) |

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Testbench stimulus and checks on the rising clock edge raced with the design | drive inputs and sample outputs on the falling edge |
| The 28-word ROM was not placed in an M4K block (0 memory bits) | expected: Quartus keeps very small memories in logic (19 LEs); the 128-bit RAM with synchronous read did use one M4K |
| Ex5 Fmax reported as "restricted" | the limit is the M4K block (235.07 MHz), not the logic (241.95 MHz) |
| A push-button press was sometimes stored twice in Ex5 | contact bounce: inputs that store data should also be debounced, not only synchronized |
| Handout written for the DE2-115 | DE2 device and pin file, Quartus II 9.0 Classic Timing Analyzer |

## 9. Conclusion

All five experiments worked on the DE2 and pass the self-checking testbench with 0 errors. Every design follows the same pattern: one clock, synchronized inputs as one-clock pulses, slow events as clock enables, and three-block FSMs that Quartus re-encodes as one-hot. A Mealy output reacts one step earlier than a Moore output; a controller + datapath split keeps the FSM small; and a memory goes into an embedded block only if it has a synchronous read and is large enough.
