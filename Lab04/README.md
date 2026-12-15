# Lab04 — Basic Building Blocks of the Single-Cycle Microprocessor using Verilog

**Status:** Completed · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog · **Report:** [PDF](report/DSD_Lab4_Building_Blocks_of_CPU_Design_DangChiThanh.pdf)

## 1. Objectives

- Design every block of the single-cycle MIPS datapath as a separate Verilog module and know the width of each port.
- Write combinational blocks with `assign` / `always @(*)` and sequential blocks with `always @(posedge clk)`.
- Describe memories: a ROM loaded with `$readmemh`, a RAM with synchronous write and asynchronous read, a register file with two read ports.
- Verify each block with a self-checking testbench, then test it on the board with switches, keys and displays.

## 2. Design specifications

| Exp | Block | Module | Board top |
|---|---|---|---|
| 1 | Program counter register (reset, enable) | `flopr`, `flopenr` | `lab4_e1_top` |
| 2 | 32-bit adder | `adder` | `lab4_e2_top` |
| 3 | Datapath PC = PC + 4 | `pc_inc` | `lab4_e3_top` |
| 4 | Instruction memory, 64 × 32 bit, loaded from `lab4_prog.dat` | `imem` | `lab4_e4_top` |
| 5 | Instruction fetch datapath | `fetch` | `lab4_e5_top` |
| 6 | 2:1 multiplexer, sign extension, shift left 2 | `mux2`, `signext`, `sl2` | `lab4_e6_top` |
| 7 | Register file 32 × 32 bit, 2 read ports, R0 = 0 | `regfile` | `lab4_e7_top` |
| 8 | ALU: and, or, add, sub, slt (with overflow correction), zero flag | `alu` | `lab4_e8_top` |
| 9 | Data memory 64 × 32 bit, synchronous write, combinational read | `dmem` | `lab4_e9_top` |
| 10 | Register file + ALU executing R-type instructions by hand | `rtype_dp` | `lab4_e10_top` |

On the board KEY0 is the clock enable (one step per press), the switches give addresses/operands, and HEX7–0 show 32-bit values.

## 3. Design methodology

- Bottom-up: each block is written, simulated with its own testbench, and only then used by the next experiment.
- One clock (`CLOCK_50`) everywhere; KEY presses become one-clock enables (`key_pulse`), so no push-button clocks.
- Testbenches are self-checking: they compare every output with expected values (or the vector file `alu.tv`) and print PASS/FAIL.
- `lab4_board.v` holds the board helpers shared with Labs 2–3 (`hex7seg`, `tick_gen`, `key_pulse`).

## 4. Source code description

| Folder | Content |
|---|---|
| `src/rtl/` | the building blocks (`flopr`, `flopenr`, `adder`, `pc_inc`, `imem`, `fetch`, `mux2`, `signext`, `sl2`, `regfile`, `alu`, `dmem`, `rtype_dp`) |
| `src/board/` | DE2 top level of each experiment (`lab4_e1_top` … `lab4_e10_top`), `lab4_board.v`, `lab4.sdc` |
| `src/prog/` | test program `lab4_prog.asm`, machine code `.dat`, listing, assembler `mipsasm.py` |
| `src/quartus/` | `lab4.qpf`, `lab4_e1_top.qsf` (DE2 pins, all files by relative path), `lab4_prog.dat` |
| `testbench/` | `tb_*.v` for every block and `tb_boards.v` for the board tops; `alu.tv` test vectors |

Build: open `src/quartus/lab4.qpf`, set the top-level entity to `lab4_eN_top`, compile and program the DE2.

## 5. Simulation procedure

From the `Lab04` folder (Icarus Verilog):

```sh
sh simulation/run_all.sh     # logs and .vcd waveforms are written to simulation/out/
```

## 6. Simulation results

All 12 testbenches **PASS** ([run_all.out](simulation/run_all.out)): flopr/flopenr, adder (1004 tests), pc_inc, imem, fetch, mux2 (512 tests), signext/sl2, regfile, alu (16 vectors), dmem, rtype_dp and the board tops.

![flopenr](simulation/w_flopenr.png)
![fetch](simulation/w_fetch.png)
![rtype_dp](simulation/w_rtype.png)

## 7. Hardware implementation results

| Exp | Logic elements | Registers | Fmax / delay |
|---|---|---|---|
| 1 | 34 | 21 | – |
| 2 | 63 | 0 | combinational |
| 3 | 113 | 45 | – |
| 4 | 104 | 0 (ROM in logic) | – |
| 5 | 217 | 60 | – |
| 6 | 49 | 0 | tpd 14.533 ns |
| 7 | 461 | 259 | 266.52 MHz |
| 8 | 80 | 0 | tpd 18.640 ns |
| 9 | 689 | 515 | 301.3 MHz |
| 10 | 2317 | 1030 | 75.08 MHz |

All ten experiments were tested on the DE2 (photos below).

| PC register | Adder | PC + 4 |
|---|---|---|
| ![T4](evidence/p_t4.jpg) | ![T5](evidence/p_t5.jpg) | ![T6](evidence/p_t6.jpg) |
| **Instruction memory** | **Sign extension / shift** | **Register file** |
| ![T9](evidence/p_t9.jpg) | ![T13](evidence/p_t13.jpg) | ![T14](evidence/p_t14.jpg) |
| **ALU** | **Data memory** | **R-type datapath** |
| ![T16](evidence/p_t16.jpg) | ![T17](evidence/p_t17.jpg) | ![T18](evidence/p_t18.jpg) |

![Instruction fetch (Exp. 5, Table 11): steps 1-5 and the wrap-around to pc = 0x100](evidence/p_t11.jpg)

![Flow Summary Exp 7 and 9](evidence/flow_e7_e9.png)

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Quartus II 9.0 does not support `$clog2` | explicit `localparam` width in `tick_gen` |
| `$readmemh` with a parameter as file name → error 10853 | literal file name; `lab4_prog.dat` copied into the Quartus project folder |
| Register file and memories were not placed in M4K blocks | M4K blocks need a synchronous read; these memories read combinationally, so Quartus builds them from registers and LUTs |
| A register write was sometimes missed on the board (KEY0 pressed too briefly) and only noticed when the register was read later | check every write by reading the register back immediately |
| `slt` without overflow correction | fails exactly the two overflow vectors of `alu.tv` while all small board operands still pass — corner cases must be tested in simulation |

## 9. Conclusion

All ten building blocks of the single-cycle MIPS datapath were designed, verified with self-checking testbenches and tested on the board. The register file was the most demanding block (two combinational read ports, one clocked write port, R0 = 0), and the ALU testbench was the most instructive: it exposed the `slt` overflow case that board tests with small numbers never reach.
