# Lab 5 — Single-Cycle MIPS Microprocessor

Board: Terasic DE2 (Cyclone II EP2C35F672C6) · Quartus II 9.0 · [Report (PDF)](report/DSD_Lab5_Single_Cycle_Microprocessor_Design_DangChiThanh.pdf)

Single-cycle MIPS processor (Harris & Harris, *Digital Design and Computer Architecture*, ch. 7) supporting `add`, `sub`, `and`, `or`, `slt`, `lw`, `sw`, `beq`, `addi`, `j`, plus `bne` and `ori` in Experiment 6. The course files call the board top level `lab8_top`.

## Experiments

| Exp | Content | Result |
|-----|---------|--------|
| 1 | Building blocks and unit testbenches (mux2, adder, signext, flopenr, regfile, ALU, aludec, maindec, memories) | all PASS |
| 2 | Controller = main decoder + ALU decoder | 11 rows, 0 errors |
| 3 | Datapath built step by step: R-type, memory, branch programs | `prog_b_alu`, `prog_c_mem`, `prog_d_branch` PASS |
| 4 | Complete processor, checked cycle by cycle against a golden trace | `memfile` (16 instr.) and `fib` (119 instr.) PASS; CPI = 1, `fib` = 2.38 µs at 50 MHz |
| 5 | Processor on the DE2: single step, register/memory display, PASS and halt LEDs | 6 695 LEs, 3 189 registers, Fmax = 52.22 MHz; Fibonacci word 10 = 0x37, word 15 = 0x262 |
| 6 | Instruction-set extension: `bne` and `ori` | `test_ext`, `lab6_prog1`, `lab6_prog2`, `memfile` PASS; 5 508 LEs, Fmax = 44.07 MHz |

## Folders

| Folder | Contents |
|--------|----------|
| `rtl/` | base processor: `mips.v`, `controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, building blocks, `top.v` |
| `exp6/` | Experiment 6 versions of the controller and datapath (`bne`, `ori`, `immext.v`) |
| `board/` | `lab8_top.v` (DE2 top level), `lab8_board.v`, `imem_de2.v` (ROM for Quartus II 9.0), `lab8.sdc` |
| `tb/` | testbenches; `tb_top.v` compares the CPU with the golden trace of each program |
| `prog/` | test programs `.asm`, machine code `.dat`, listings, golden traces `_trace.tv`, assembler `mipsasm.py` |
| `quartus/` | `lab5.qpf`, `lab8_top.qsf` (DE2 pins), `memfile.dat`, `fib.dat`, `test_ext.dat` |
| `sim/` | `run_all.sh`, `run_all.out`, ModelSim script `wave_memfile.do` |

## Build (Quartus II 9.0)

1. Open `quartus/lab5.qpf` (top level `lab8_top`).
2. The `.qsf` currently builds the **Experiment 6** processor (`exp6/*.v`). For the base processor of Experiment 5, replace the `exp6/` files by `rtl/aludec.v`, `rtl/controller.v`, `rtl/datapath.v`, `rtl/maindec.v`, `rtl/mips.v`, `rtl/signext.v`.
3. Compile and program the DE2. The `.dat` files must stay in `quartus/`.

Board controls (from `board/lab8_top.v`):

- KEY0 = execute one instruction, KEY1 = reset.
- SW17 = run continuously (SW16: 2 or 50 instructions/s).
- SW12 = program: 0 `memfile`; 1 `test_ext` (Exp. 6) or `fib` (Exp. 5, parameter `PROG1`).
- SW15–13 = what HEX7–0 show (PC, instruction, ALU result, register SW4–0, memory word SW10–5, …).
- LEDG0 = PASS (7 written to address 84), LEDG7 = halted, LEDR = control signals.

## Simulation (Icarus Verilog)

```sh
cd Lab5
sh sim/run_all.sh          # unit tests, programs, board top, Exp. 6
```

The last test runs `lab6_prog1` on the base processor and is expected to fail: without Experiment 6 the CPU cannot execute `bne`.

New programs: `cd prog && python3 mipsasm.py myprog.asm`.

## Results

Datapath highlighted for `lw`:

![lw datapath](images/f3_lw.png)

| Fetch | `or` | `sw` | `beq` |
|---|---|---|---|
| ![fetch](images/sA_fetch.png) | ![or](images/sB_or.png) | ![sw](images/sC_sw.png) | ![beq](images/sD_beq.png) |

ModelSim waveforms of `lw` and `beq`:

![wave lw](images/wave_lw.png)
![wave beq](images/wave_beq.png)

Board (Experiment 5 and 6):

| Reset | `lw` | `beq` | PASS LED |
|---|---|---|---|
| ![reset](images/photo_e5_reset.jpg) | ![lw](images/photo_e5_lw.jpg) | ![beq](images/photo_e5_beq.jpg) | ![pass](images/photo_e5_pass.jpg) |
| **fib word 10** | **fib word 15** | **Exp. 6 word 21** | **Exp. 6 word 22** |
| ![w10](images/photo_e5_word10.jpg) | ![w15](images/photo_e5_word15.jpg) | ![w21](images/photo_e6_word21.jpg) | ![w22](images/photo_e6_word22.jpg) |

Flow Summary and Fmax:

![Exp 5 flow](images/e5_flow.png)
![Exp 6 flow](images/e6_flow.png)
