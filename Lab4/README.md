# Lab 4 — Building Blocks of CPU Design (MIPS)

Board: Terasic DE2 (Cyclone II EP2C35F672C6) · Quartus II 9.0 · [Report (PDF)](report/DSD_Lab4_Building_Blocks_of_CPU_Design_DangChiThanh.pdf)

## Experiments

| Exp | Block | RTL | Board top | Result |
|-----|-------|-----|-----------|--------|
| 1 | Program counter register (`flopr`, `flopenr`) | `flopr.v`, `flopenr.v` | `lab4_e1_top` | 21 registers |
| 2 | 32-bit adder | `adder.v` | `lab4_e2_top` | 63 LEs, combinational |
| 3 | Datapath PC = PC + 4 | `pc_inc.v` | `lab4_e3_top` | 113 LEs, 45 registers |
| 4 | Instruction memory (64 words, `$readmemh`) | `imem.v` | `lab4_e4_top` | 104 LEs, 0 memory bits (asynchronous read → logic) |
| 5 | Instruction fetch datapath | `fetch.v` | `lab4_e5_top` | 217 LEs, 60 registers; verified in simulation |
| 6 | 2:1 multiplexer, sign extension, shift left 2 | `mux2.v`, `signext.v`, `sl2.v` | `lab4_e6_top` | 49 LEs |
| 7 | Register file 32 × 32 (R0 = 0) | `regfile.v` | `lab4_e7_top` | 461 LEs, 259 registers, Fmax = 266.52 MHz |
| 8 | ALU (and, or, add, sub, slt, zero flag) | `alu.v` | `lab4_e8_top` | 80 LEs |
| 9 | Data memory | `dmem.v` | `lab4_e9_top` | 689 LEs, 515 registers, Fmax = 301.3 MHz |
| 10 | Register file + ALU executing R-type instructions | `rtype_dp.v` | `lab4_e10_top` | 2317 LEs, 1030 registers, Fmax = 75.08 MHz |

`board/lab4_board.v` holds the board helpers shared with Labs 2–3: `hex7seg`, `tick_gen`, `key_pulse`.

## Folders

| Folder | Contents |
|--------|----------|
| `rtl/` | the CPU building blocks |
| `board/` | one DE2 top level per experiment, `lab4.sdc` |
| `tb/` | self-checking testbenches, `alu.tv` test vectors |
| `prog/` | test program `lab4_prog.asm`, its machine code `.dat`, the assembler `mipsasm.py` |
| `quartus/` | `lab4.qpf`, `lab4_e1_top.qsf` (DE2 pins, all files with relative paths), `lab4_prog.dat` |
| `sim/` | `run_all.sh` and its output `run_all.out` |

## Build (Quartus II 9.0)

1. Open `quartus/lab4.qpf`.
2. Set the top-level entity to `lab4_eN_top` (Exp. 9 is currently selected).
3. Compile and program the DE2. `lab4_prog.dat` must stay in `quartus/` for the instruction memory.

## Simulation (Icarus Verilog)

```sh
cd Lab4
sh sim/run_all.sh          # every line ends with PASS; logs and .vcd files go to sim/out/
```

## Results

| PC register (Table 4) | 32-bit adder (Table 5) |
|---|---|
| ![Table 4](images/p_t4.jpg) | ![Table 5](images/p_t5.jpg) |
| **PC + 4 (Table 6)** | **Instruction memory (Table 9)** |
| ![Table 6](images/p_t6.jpg) | ![Table 9](images/p_t9.jpg) |
| **Sign extension / shift (Table 13)** | **Register file (Table 14)** |
| ![Table 13](images/p_t13.jpg) | ![Table 14](images/p_t14.jpg) |
| **ALU (Table 16)** | **Data memory (Table 17)** |
| ![Table 16](images/p_t16.jpg) | ![Table 17](images/p_t17.jpg) |

R-type datapath on the board (Table 18):

![Table 18](images/p_t18.jpg)

Waveforms (Icarus Verilog):

![flopenr](images/w_flopenr.png)
![pc_inc](images/w_pc_inc.png)
![fetch](images/w_fetch.png)
![rtype_dp](images/w_rtype.png)

Flow Summary of Exp. 7 and Exp. 9:

![Flow summary](images/flow_e7_e9.png)
