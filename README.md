# DSD-Lab-Experiments

Digital System Design Laboratory Experiments

| | |
|---|---|
| **Student name** | Đặng Chí Thành |
| **Student ID** | EEEEIU23023 |
| **Course** | EE117IU – Digital System Design Laboratory, International University, VNU-HCMC |
| **Instructor** | Dr. Vo Minh Thanh |
| **Semester** | Semester 1, 2026–2027 |
| **GitHub username** | [dang-chi-thanh](https://github.com/dang-chi-thanh) |
| **Board / tools** | Terasic DE2 (Cyclone II EP2C35F672C6), Quartus II 9.0, ModelSim, Icarus Verilog / EDA Playground |

## Course objectives

- Describe combinational and sequential circuits in Verilog and VHDL using dataflow, behavioral and structural styles.
- Verify every design with self-checking testbenches before it goes to hardware.
- Implement designs on an FPGA: pin assignment, synthesis, timing analysis (Fmax), programming and testing on the board.
- Design with a single clock, clock enables, synchronized inputs, FSMs and the controller–datapath structure.
- Use embedded memories (ROM, RAM) and build the blocks of a processor.
- Build and verify a complete MIPS microprocessor (single-cycle, multicycle and pipelined) and a pipelined RISC-V processor, and run programs on the FPGA.

## Laboratory experiments

| Experiment | Title | Status |
|---|---|---|
| [Lab01](Lab01) | Basic Combinational Logic Circuits in FPGA using Verilog | Completed |
| [Lab02](Lab02) | Arithmetic, Display and Sequential Building Blocks in FPGA using Verilog and VHDL | Completed |
| [Lab03](Lab03) | Finite State Machines, Controller-Datapath Design and Memories (ROM, RAM) in FPGA using Verilog and VHDL | Completed |
| [Lab04](Lab04) | Basic Building Blocks of the Single-Cycle Microprocessor using Verilog | Completed |
| [Lab05](Lab05) | Single-Cycle MIPS Microprocessor Design using Verilog | Completed |
| [Lab06](Lab06) | Design of a Multicycle MIPS Microprocessor on an FPGA Kit | Completed |
| [Lab07](Lab07) | Design of a Pipelined MIPS Processor on an FPGA Kit | Completed |
| [Lab08](Lab08) | Design of a Pipelined RISC-V Processor on an FPGA Kit | Completed |

## Repository structure

```
DSD-Lab-Experiments/
├── README.md
├── .gitignore
├── Lab01/
│   ├── README.md        experiment description and results
│   ├── src/             Verilog/VHDL design sources (+ Quartus .qpf/.qsf with the DE2 pin assignments)
│   ├── testbench/       testbenches and test vectors
│   ├── simulation/      simulation logs, waveforms, simulation scripts
│   ├── evidence/        board photos, Flow Summary, Fmax, RTL/State Machine Viewer screenshots
│   └── report/          laboratory report (PDF)
├── Lab02/ … Lab08/      same structure
```

## Completion summary

| Experiment | Source | Testbench | Simulation | FPGA evidence | Report |
|---|---|---|---|---|---|
| Lab01 | ✔ | ✔ (19 testbenches, all PASSED) | ✔ | ✔ | ✔ |
| Lab02 | ✔ | ✔ (0 errors → PASS) | ✔ | ✔ | ✔ |
| Lab03 | ✔ | ✔ (0 errors → PASS) | ✔ | ✔ | ✔ |
| Lab04 | ✔ | ✔ (12 testbenches, all PASS) | ✔ | ✔ | ✔ |
| Lab05 | ✔ | ✔ (all PASS, incl. `memfile` and `fib`) | ✔ | ✔ | ✔ |
| Lab06 | ✔ | ✔ (all PASS, incl. `tb_top +cov` and Ex 12 `jal`) | ✔ | ✔ | ✔ |
| Lab07 | ✔ | ✔ (all PASS, incl. fault injection F1–F10 and `bne` regression) | ✔ | ✔ | ✔ |
| Lab08 | ✔ | ✔ (all PASS, incl. 200 random programs and mutation analysis) | ✔ | ✔ | ✔ |

## Notes for the DE2 and Quartus II 9.0

The handouts target the DE2-115 (Cyclone IV E) and TimeQuest. All designs here were built for the **DE2 (Cyclone II)** with **Quartus II 9.0**:

- DE2 pin assignments (stored in each `.qsf`); Fmax from the Classic Timing Analyzer.
- `$clog2` is not supported, so counter widths are explicit `localparam`s.
- `$readmemh` with a parameter as the file name gives error 10853, so file names are written as literals.
- The Cyclone II has M4K blocks with a synchronous read; memories with an asynchronous read are built from logic elements.
- Quartus II 9.0 can still turn a register array into an M4K RAM (Auto RAM Replacement), which changes the read timing: the pipelined register files (Lab07, Lab08) use `(* ramstyle = "logic" *)` and `AUTO_RAM_RECOGNITION OFF`.

Build outputs (`db/`, `incremental_db/`, `*.sof`, reports) and videos are excluded by `.gitignore`.

---
Coursework for EE117IU. Please do not copy it for your own submission.
