# Lab05 — Single-Cycle MIPS Microprocessor Design using Verilog

**Status:** Completed · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog, ModelSim · **Report:** [PDF](report/DSD_Lab5_Single_Cycle_Microprocessor_Design_DangChiThanh.pdf)

## 1. Objectives

- Explain how each instruction flows through the single-cycle datapath and which control signals it needs.
- Write the main decoder and the ALU decoder from their truth tables.
- Assemble a hierarchical processor from tested building blocks.
- Verify it with unit testbenches, a manual cycle-by-cycle check and a self-checking testbench against a golden model.
- Run programs on the FPGA and extend the instruction set (`bne`, `ori`) with a full regression test.

## 2. Design specifications

- 32-bit single-cycle MIPS (Harris & Harris, DDCA ch. 7): `add`, `sub`, `and`, `or`, `slt`, `lw`, `sw`, `beq`, `addi`, `j`; Experiment 6 adds `bne` and `ori` (zero-extended immediate).
- Instruction ROM and data RAM of 64 words each; register file 32 × 32 bit.
- Board top level `lab8_top` (course naming): runs on `CLOCK_50` with a clock **enable** — no divided or gated clock.

| Exp | Content |
|---|---|
| 1 | Building blocks and unit testbenches |
| 2 | Controller = main decoder + ALU decoder |
| 3 | Datapath built step by step (R-type, memory, branch programs) |
| 4 | Complete processor, checked against a golden trace |
| 5 | Processor on the DE2 (single step / run, display of PC, instruction, registers, memory, control signals) |
| 6 | Instruction-set extension: `bne` and `ori` |

Board controls: KEY0 = one instruction, KEY1 = reset, SW17 = run (SW16: 2 or 50 instr/s), SW12 = program, SW15–13 = display select, SW10–5 = memory word, SW4–0 = register; LEDG0 = PASS (7 written to address 84), LEDG7 = halted, LEDR = control signals.

## 3. Design methodology

1. Build and unit-test every block (Exp. 1) and the controller (Exp. 2).
2. Grow the datapath one instruction class at a time, each with its own test program (Exp. 3).
3. Integrate the processor; `tb_top` compares every cycle with the golden trace produced by the assembler `mipsasm.py` (Exp. 4).
4. Add the board wrapper with clock enable, display multiplexer and PASS/halt detection (Exp. 5).
5. Extend the ISA and re-run the full regression, including the old programs (Exp. 6).

## 4. Source code description

| Folder | Content |
|---|---|
| `src/rtl/` | `mips.v`, `controller.v`, `maindec.v`, `aludec.v`, `datapath.v`, building blocks, `imem.v`, `dmem.v`, `top.v` |
| `src/exp6/` | Experiment 6 versions of `maindec`, `aludec`, `controller`, `datapath`, `mips` and `immext.v` |
| `src/board/` | `lab8_top.v` (DE2 top level), `lab8_board.v`, `imem_de2.v` (ROM for Quartus II 9.0), `lab8.sdc` |
| `src/prog/` | test programs `.asm`, machine code `.dat`, listings, golden traces `_trace.tv`, assembler `mipsasm.py` |
| `src/quartus/` | `lab5.qpf`, `lab8_top.qsf` (DE2 pins), `memfile.dat`, `fib.dat`, `test_ext.dat` |
| `testbench/` | unit testbenches, `tb_top.v` (golden-model check), `tb_top_manual.v`, `tb_lab8_top.v` |

Build: open `src/quartus/lab5.qpf` (top `lab8_top`). The `.qsf` builds the Experiment 6 processor (`src/exp6/*.v`); for Experiment 5 use `src/rtl/` versions of `aludec`, `controller`, `datapath`, `maindec`, `mips`, `signext` instead.

## 5. Simulation procedure

From the `Lab05` folder:

```sh
sh simulation/run_all.sh            # Icarus Verilog, every testbench; output in simulation/out/
```

ModelSim waveform of `memfile`: change directory to `Lab05/simulation/out` and run `do ../wave_memfile.do`.

## 6. Simulation results

All testbenches **PASS** ([run_all.out](simulation/run_all.out)):

- Unit tests: mux2, adder, signext, flopenr, regfile, alu, aludec, maindec, memories; controller 11 rows.
- Programs: `prog_b_alu`, `prog_c_mem`, `prog_d_branch`, `memfile` (16 instructions), `fib` (119 instructions) — 0 errors.
- Board top `lab8_top`: PASS LED = 1. Experiment 6: `test_ext`, `lab6_prog1`, `lab6_prog2`, `memfile` PASS.
- The last run is expected to fail: the base processor cannot execute `bne`.

CPI = 1, so `fib` takes 119 × 20 ns = 2.38 µs at 50 MHz.

![wave lw](simulation/wave_lw.png)
![wave beq](simulation/wave_beq.png)

## 7. Hardware implementation results

| Design | Logic elements | Registers | Memory bits | Fmax |
|---|---|---|---|---|
| Exp. 5 (base processor) | 6 695 | 3 189 | 0 | 52.22 MHz |
| Exp. 6 (`bne`, `ori`) | 5 508 | 3 189 | 0 | 44.07 MHz |

Critical path (Exp. 5): `pcreg` → instruction ROM → register file → ALU → data memory → result mux → register file — the `lw` path of DDCA 7.3.4. On the board: single-stepping `memfile` shows the LEDs of Table 22 for all 16 instructions and lights the PASS LED; `fib` gives word 10 = 0x37 (55), word 15 = 0x262 (610), `$s0` = R[16] = 0x3DB (987) and halts (LEDG7) after 0x77 = 119 instructions.

| Reset | `lw` | `beq` | PASS |
|---|---|---|---|
| ![reset](evidence/photo_e5_reset.jpg) | ![lw](evidence/photo_e5_lw.jpg) | ![beq](evidence/photo_e5_beq.jpg) | ![pass](evidence/photo_e5_pass.jpg) |
| **fib word 10** | **fib word 15** | **Exp. 6 word 21** | **Exp. 6 word 22** |
| ![w10](evidence/photo_e5_word10.jpg) | ![w15](evidence/photo_e5_word15.jpg) | ![w21](evidence/photo_e6_word21.jpg) | ![w22](evidence/photo_e6_word22.jpg) |
| **fib: LEDG7 on, 0x76 instr.** | **fib: 0x77 = 119 instr.** | **fib `$s0` = 0x3DB** | |
| ![c76](evidence/photo_e5_fib_count76.jpg) | ![c77](evidence/photo_e5_fib_count77.jpg) | ![s0](evidence/photo_e5_fib_s0.jpg) | |

![memfile single step: the 16 instructions with HEX = instruction, LEDR11-0 = ALUControl and control signals](evidence/photo_e5_memfile_steps.jpg)

![Exp 5 Flow Summary](evidence/e5_flow.png)
![lw datapath](evidence/f3_lw.png)

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Quartus II 9.0 rejects `$clog2` | explicit `localparam W = 26` in `tick_gen` |
| `$readmemh` with a parameter as file name → error 10853; an empty ROM shows only 00000000 | `board/imem_de2.v` selects the program with literal file names; `.dat` files copied into the Quartus folder |
| Register file and data memory built from ~3 000 flip-flops instead of RAM blocks | expected: they read asynchronously, which the M4K blocks do not support |
| `slt` without overflow correction | `tb_alu` fails exactly vectors #14 and #15 while `memfile` and `fib` still pass — found by the unit test in seconds |
| Exp. 6 Fmax 44.07 MHz < 50 MHz | still correct on the board because `en` is active at most once every 1 000 000 clocks; a full-speed design would need pipelining or a slower clock |

## 9. Conclusion

The single-cycle MIPS processor was built from tested blocks, verified cycle by cycle against a golden model and run on the DE2 (PASS LED, Fibonacci numbers in memory). Most board problems came from the tools, not the processor; the self-checking testbenches found the real design bugs quickly and named the failing signal, which the board alone would not have shown.
