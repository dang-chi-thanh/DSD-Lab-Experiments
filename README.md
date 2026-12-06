# Digital System Design Lab (EE117IU) — Labs 1–5

- **Course:** EE117IU – Digital System Design Laboratory, International University, VNU-HCMC
- **Instructor:** Dr. Vo Minh Thanh
- **Student:** Đặng Chí Thành – EEEEIU23023
- **Board:** Terasic DE2 (Altera Cyclone II EP2C35F672C6, 50 MHz clock)
- **Tools:** Quartus II 9.0 (Classic Timing Analyzer), ModelSim, Icarus Verilog / EDA Playground

## Labs

| Lab | Topic | Experiments | Folder | Report |
|-----|-------|-------------|--------|--------|
| 1 | Basic combinational circuits in three modeling styles (dataflow, behavioral, gate-level/structural): logic gates, half/full adder, 4-bit ripple carry adder, 2:1 / 4:1 / 16:1 multiplexers | 7 | [Lab1](Lab1) | [PDF](Lab1/report/EEEEIU23023_DangChiThanh_Lab1_Report.pdf) |
| 2 | Combinational and sequential building blocks: 7-segment decoder, 4-bit ALU, latches and flip-flops, clock enables and BCD stopwatch, shift registers and LFSR, mixed Verilog/VHDL | 6 | [Lab2](Lab2) | [PDF](Lab2/report/DSD_Lab2_DangChiThanh_EEEEIU23023.pdf) |
| 3 | Finite state machines and memories: key synchronizer, "1011" Moore/Mealy detector, traffic-light controller, ROM scroller, RAM recorder | 5 | [Lab3](Lab3) | [PDF](Lab3/report/DSD_Lab3_DangChiThanh_EEEEIU23023.pdf) |
| 4 | Building blocks of a MIPS CPU: PC, adder, instruction memory, fetch, mux/sign-extend, register file, ALU, data memory, R-type datapath | 10 | [Lab4](Lab4) | [PDF](Lab4/report/DSD_Lab4_Building_Blocks_of_CPU_Design_DangChiThanh.pdf) |
| 5 | Single-cycle MIPS processor: controller, datapath, complete CPU, CPU on the DE2, `bne` and `ori` extension | 6 | [Lab5](Lab5) | [PDF](Lab5/report/DSD_Lab5_Single_Cycle_Microprocessor_Design_DangChiThanh.pdf) |

Each lab folder has its own README with the experiment list, build and simulation steps, results and photos.

## Repository layout

```
DSD-Labs/
├── Lab1/   Ex1..Ex7/<Model>/ (module, DE2 top level, testbench)    images/  report/
├── Lab2/   quartus/ (lab2_ex1..6.v, bcd_counter_vhd.vhd, lab2.qpf/.qsf)  sim/  images/  report/
├── Lab3/   quartus/Ex1..Ex5/ (one Quartus project per experiment)      sim/  images/  report/
├── Lab4/   rtl/  board/  tb/  prog/  quartus/  sim/                      images/  report/
├── Lab5/   rtl/  exp6/  board/  tb/  prog/  quartus/  sim/               images/  report/
├── .gitignore
└── README.md
```

## Simulation results

| Lab | Testbench | Result |
|-----|-----------|--------|
| 1 | 19 self-checking testbenches (ModelSim) | all PASSED |
| 2 | `tb_lab2.v` (Ex1–Ex5), `tb_bcd_vhd.vhd` (Ex6) | 0 errors → PASS |
| 3 | `tb_lab3.v` (Ex1–Ex5) | 0 errors → PASS |
| 4 | `sim/run_all.sh` (12 testbenches) | all PASS |
| 5 | `sim/run_all.sh` (unit tests, `memfile`, `fib`, Exp. 6 programs) | all PASS |

## Notes for Quartus II 9.0 and the DE2

The handouts are written for the DE2-115 (Cyclone IV E) and TimeQuest. Everything here was built for the **DE2 (Cyclone II)** with Quartus II 9.0, so:

- Pin assignments are the DE2 ones (inside each `.qsf`), and Fmax comes from the Classic Timing Analyzer.
- `$clog2` is not supported, so counter widths are written as explicit `localparam`s.
- `$readmemh` with a parameter as file name gives error 10853. Lab 5 uses `board/imem_de2.v` with literal file names instead.
- The Cyclone II has M4K memory blocks (synchronous read). Memories with an asynchronous read (register file, data memory, instruction ROM) are built from logic elements and registers.
- `.dat` program files must be in the Quartus project folder (`quartus/`).

Build outputs (`db/`, `incremental_db/`, `*.sof`, `*.pof`, reports) and videos are not in the repository; see `.gitignore`.

---
Coursework for EE117IU. Please do not copy it for your own submission.
