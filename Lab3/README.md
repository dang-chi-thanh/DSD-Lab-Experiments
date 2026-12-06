# Lab 3 — Finite State Machines and Memories

Board: Terasic DE2 (Cyclone II EP2C35F672C6) · Quartus II 9.0 · [Report (PDF)](report/DSD_Lab3_DangChiThanh_EEEEIU23023.pdf)

## Experiments

| Ex | Design | Top-level entity | Result |
|----|--------|------------------|--------|
| 1 | `key_pulse`: 2-FF synchronizer + edge detector, "one key press = one clock pulse" (compared with level counting) | `lab3_ex1` | 88 LEs, 46 registers, Fmax = 249.81 MHz |
| 2 | Overlapping "1011" sequence detector: Moore (Verilog and VHDL) and Mealy side by side, one bit per KEY1 press | `lab3_ex2` | 53 LEs, 28 registers, Fmax = 344.71 MHz |
| 3 | Traffic-light controller: 6-state Moore FSM + down-counting timer, pedestrian button, fast mode | `lab3_ex3` | 8-2-1-8-2-1 s cycle, one-hot encoding, no unsafe lamp state |
| 4 | ROM scroller: 28-character message on HEX7–0, 56-bit shift register, 4 speeds and pause | `lab3_ex4` | 267 LEs, 161 registers, 0 memory bits (ROM built in logic), Fmax = 177.24 MHz |
| 5 | RAM pattern recorder/player: 16 × 8 RAM + controller FSM (REC / WRITE / PLAY) | `lab3_ex5` | 122 LEs, 46 registers, 128 memory bits (M4K), Fmax = 235.07 MHz (limited by the M4K) |

`key_pulse.v` and `lab3_common.v` (`hex7seg`, `tick_gen`) are shared by several experiments.

## Build (Quartus II 9.0)

Each experiment has its own folder under `quartus/`:

| Folder | Project | Notes |
|--------|---------|-------|
| `Ex1`, `Ex2`, `Ex3` | `lab03.qpf` (revision `lab03_ex1`) | the top-level entity in the `.qsf` is `lab3_ex1`, `lab3_ex2`, `lab3_ex3` |
| `Ex4` | `lab3_ex4.qpf` | |
| `Ex5` | `lab3_ex5.qpf` | |

Open the `.qpf`, compile and program the DE2.

## Simulation

`sim/design.sv` contains all Lab 3 modules in one file (as used on EDA Playground):

```sh
cd sim
iverilog -g2012 -s tb_lab3 -o tb_lab3.vvp design.sv tb_lab3.v
vvp tb_lab3.vvp            # RESULT: 0 errors -> PASS
```

The full transcript is in `sim/tb_lab3_log.txt`.

![tb_lab3 transcript](images/sim_log.png)

## State diagrams

| Moore "1011" | Mealy "1011" |
|---|---|
| ![Moore](images/fsm_moore.png) | ![Mealy](images/fsm_mealy.png) |
| **Traffic light** | **Recorder** |
| ![Traffic light](images/fsm_tl.png) | ![Recorder](images/fsm_rec.png) |

State Machine Viewer of the traffic-light FSM and RAM Summary of Ex5:

![State machine viewer](images/ex3_sm.png)
![RAM summary](images/ex5_ram.png)

## Board photos

| Ex1 — key_pulse | Ex2 — sequence detector |
|---|---|
| ![Ex1](images/ex1_photos.jpg) | ![Ex2](images/ex2_photos.jpg) |
| **Ex3 — traffic-light phases** | **Ex3 — pedestrian request and fast mode** |
| ![Ex3 states](images/ex3_states.jpg) | ![Ex3 pedestrian](images/ex3_ped.jpg) |
| **Ex4 — ROM scroller** | **Ex5 — RAM recorder** |
| ![Ex4](images/ex4_photos.jpg) | ![Ex5](images/ex5_photos.jpg) |
