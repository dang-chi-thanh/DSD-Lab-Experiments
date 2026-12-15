# Lab08 — Design of a Pipelined RISC-V Processor on an FPGA Kit

**Status:** Completed (simulation Ex 0–17, board Ex 0, 1, 2, 3, 5 and 17; Ex 18 optional, not done) · **Report:** [PDF](report/DSD_Lab8_Pipelined_RISCV_FPGA_DangChiThanh.pdf) · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog 12, Python 3.6 (EDA Playground)

## 1. Objectives

- Build the five-stage pipelined RISC-V processor of the lecture (Harris & Harris, RISC-V edition) from tested building blocks.
- Assemble the pipeline in nine steps (Fetch → Decode → control/extend → Execute → Memory → Writeback → forwarding → load-use stall → flush) and check each step cycle by cycle.
- Verify the complete processor with a golden model (`rvgold.py`), 200 constrained-random programs and fault injection (18 mutants).
- Run the processor on the FPGA kit in step and run mode and observe PC, instruction, registers, memory and hazard signals.

## 2. Design specifications

- RV32I subset: `add`, `sub`, `and`, `or`, `slt`, `addi`, `andi`, `ori`, `slti`, `lw`, `sw`, `beq`, `jal`.
- 5 stages (F, D, E, M, W); 64-word instruction and data memories; register file written on the falling edge.
- Hazard unit: ForwardAE/BE (Memory before Writeback, x0 never forwarded), load-use stall (StallF, StallD, FlushE), branches and jumps resolved in Execute (FlushD, FlushE).
- `riscvtest.s`: 19 instructions, 28 cycles (1 stall, 4 flushed slots), CPI = 24 / 19 = 1.263 without the pipeline fill; x2 = 25 is stored to address 100, last check in cycle 26.

| Ex | Content | Ex | Content |
|---|---|---|---|
| 0 | tools, RISC-V subset, assembler, first board design | 9 | step 3: control decoders + extend unit |
| 1 | pipeline registers flopr, flopenr, floprc, flopenrc | 10 | step 4: Execute stage |
| 2 | mux2/mux3, adder, extend unit | 11 | step 5: Memory stage |
| 3 | ALU (slt with overflow correction) | 12 | step 6: Writeback (datapath without hazard unit) |
| 4 | register file and memories | 13 | step 7: forwarding |
| 5 | main decoder, ALU decoder, pipelined controller | 14 | step 8: load-use stall |
| 6 | hazard unit | 15 | step 9: flush – the complete processor |
| 7 | step 1: Fetch stage | 16 | verification: random programs, mutation analysis |
| 8 | step 2: Decode register + register file | 17 | processor on the DE2 (step / run mode) |

Board controls (Ex 17): KEY0 = reset, KEY1 = step, SW9 = run (≈ 3 Hz), SW7–5 = sel (PCF, InstrD, ALUResultM, x[addr], Mem[addr×4], cycles, ResultW, WriteDataM), SW4–0 = addr; HEX7–0 = 32-bit value; LEDR0 StallD, LEDR1 FlushD, LEDR2 FlushE, LEDR7 CPU clock, LEDR8 MemWrite, LEDR9 done; LEDG3–2 ForwardAE, LEDG1–0 ForwardBE. Demos Ex 0–5: SW17–15 select the demo (HEX7 = Lab number).

## 3. Design methodology

1. Prepare the expected values on paper (Home Exercises), then prove each block with its self-checking testbench (Ex 1–6).
2. Build the pipeline one block at a time (Ex 7–15). Steps 1–5 are compared with `step_expect.py`, steps 6–9 with the golden model `rvgold.py`, which predicts every register write and store together with its cycle.
3. After every step the programs that need the new block start to pass (table of all programs on all processors, Ex 12–15).
4. Verify the complete processor (Ex 16): 200 constrained-random programs, mutation analysis, own fault injection, and an improved testbench.
5. Simulate the board wrapper (`tb_board`) – also with my DE2 version – and implement it on the DE2 (Ex 17).

## 4. Source code description

| Folder | Content |
|---|---|
| `src/rtl/` | final design (code pack `src/`): `flopr`, `flopenr`, `floprc`, `flopenrc`, `mux2`, `mux3`, `adder`, `extend`, `alu`, `regfile`, `maindec`, `aludec`, `controller`, `hazard`, `datapath`, `riscv`, `imem`, `dmem`, `top` |
| `src/steps/` | intermediate designs `step1_fetch` … `step8_stall`, `forward.v`, `hazard_ls.v` (step 9 = `src/rtl`) |
| `src/tests/` | test programs (`riscvtest*`, `t1_forward`, `t2_lwstall`, `t3_branch`), `riscvtest_nops1.s` (Ex 12 Q4), `t6_m16.s` (Ex 16 Part C.4) |
| `src/tools/` | `rvgold.py`, `step_expect.py`, `rand_test.py`, `mutate.py` (Python 3.6 compatible), `rvasm.py` – my two-pass RV32I assembler used instead of the binutils (`asm.sh` calls it), `vcdtrim.py` |
| `src/fpga/` | board files of the code pack: `lab_demos.v`, `cpu_board.v`, debug processor (`riscv_dbg`, `datapath_dbg`, `regfile_dbg`, `dmem_dbg`), `imem_rom.v`, `debounce.v`, `hex7seg.v`, DE10-Lite / Basys 3 tops |
| `src/fpga_de2/` | my DE2 version: `top_de2_lab.v` (Ex 0–5, all demos in one design), `top_de2.v` (Ex 17), `cpu_board.v`, `imem_q9.v`, `regfile_dbg.v`, `dmem_dbg.v` (see section 8) |
| `src/quartus/` | `quartus_lab` (Ex 0–5) and `quartus_cpu` (Ex 17) – EP2C35F672C6, DE2 pins |
| `testbench/` | testbenches of the code pack (`tb_flops` … `tb_hazard`, `tb_step1`–`5`, `tb_top`, `testbench`, `tb_board`, `tb_demos`); `tb_controller_m13.v` = `tb_controller` with a not-taken branch (kills mutant M13) |
| `simulation/` | `eda_playground/run8.sh` (regression + Lab 16 + experiments), `runD.sh`; `logs/` (all logs of the run); `render/` (waveform, pipeline-diagram and log renderers) |

## 5. Simulation procedure

On EDA Playground (Icarus Verilog 12.0, "Use run.bash"): the code pack is uploaded as a base64 `tar.xz` (`pk_b64.txt`) and `run.bash` runs `run8.sh`, which is `run_all.sh` without Lab 18 plus the Lab 16 tests and the experiments of the check questions. Locally, with Icarus Verilog and Python 3 in the code pack folder:

```sh
sh run_all.sh                       # tools/asm.sh -> tools/rvasm.py
python3 tools/rand_test.py 200
python3 tools/mutate.py
```

## 6. Simulation results

- **Regression:** 20 PASS, 0 FAIL (= 26 of the manual minus the 6 of Lab 18); golden-model results of all programs identical to the reference; step 6–9 table identical to the manual; textbook testbench "Simulation succeeded (cycle 25)".
- **Ex 16:** random 200 PASS, 0 FAIL (11 294 instructions, 13 364 cycles, 206 stalls, 1 064 flush bubbles, CPI 1.112); mutation analysis: unit tests kill 15/18, system tests 16/18.
- **Experiments:** slt without overflow correction → `tb_alu` 76 errors, all programs still PASS (M15); register file on the rising edge → `tb_regfile` 16 errors, `riscvtest_nops` FAIL; one nop removed (Ex 12) → step 6 FAIL in cycle 27 (`x5 <- 0`), complete processor PASS; ForwardAE error → tb_top reports cycle/register/value, textbook testbench only TIMEOUT; stall without Rs2D → only `t2_lwstall` and 85/200 random programs fail; `tb_controller` with ZeroE = 0 kills M13 (unit tests 16/18); M16 needs a branch ≥ 2048 bytes: `t6_m16.s` kills it with a 1024-word instruction memory.

| Pipeline diagram of riscvtest (Ex 15) | Load-use stall, forwarding, flush (Ex 15) |
|---|---|
| ![pipeline](evidence/ex15_1_pipeline_riscvtest.png) | ![stall](evidence/ex15_2_wave_stall_jal.png) |

![forwarding](evidence/ex13_1_wave_forwarding.png)

*Waveforms are drawn from the VCD files of the EDA Playground runs (`simulation/render/wave.py`), pipeline diagrams from the `+trace` output.*

## 7. Hardware implementation results

| Ex | Project | Result on the DE2 |
|---|---|---|
| 0 | `quartus_lab` (SW17–15 = 000) | switches → LEDs and digits: 000A, 03FF, 0201; 236 LEs, timing met |
| 1 | `quartus_lab` (001) | 0300 (reset), 0303 (load), 0503 with LEDR = 05 (flopenrc holds 03, floprc loads 05), 0500 (clear has priority over en) |
| 2 | `quartus_lab` (010) | all 10 immediates of Table H2.1 (0005, FFF7, 0060, 0054, 0020, 0030, 0008, FFFC, 0008, FFF8); beq -4 with the wrong ImmSrc = 00 → FFE2 |
| 3 | `quartus_lab` (011) | 3-bit calculator: all 7 rows of Table 3.1 (0005, 0000 + zero, FFFE, 0001, 0000 + zero, 0002, FFFF) |
| 5 | `quartus_lab` (101) | main and ALU decoder outputs of all 14 instructions (lw … jal and the bubble) as in `tb_demos` |
| 17 | `quartus_cpu` | step mode: all checkpoints of Table H17.1 (PCF, InstrD, StallD/FlushD/FlushE/MemWrite, ForwardAE/BE on LEDG) as in `tb_board`; done at press 26; x2 = 0x19, x9 = 0x12, Mem[100] = 0x19, Mem[96] = 7, cycles = 0x1A; run mode PCF 50 → 54 → 58 |

Synthesis (Quartus II 9.0, EP2C35F672C6): processor 5 505 LEs (17 %), 3 582 registers, 90 memory bits; Fmax 63.83 MHz for CLOCK_50 (critical path: Writeback → register-file write, a half-cycle path).

![steps](evidence/ex17_1_board_steps.jpg)

| Registers and memory after press 26 | Run mode |
|---|---|
| ![values](evidence/ex17_2_board_registers_memory.jpg) | ![run](evidence/ex17_3_board_run.jpg) |

## 8. Problems encountered and solutions

| Problem | Solution |
|---|---|
| Code pack written for the Basys 3 / DE10-Lite | DE2 tops: `top_de2_lab.v` builds all five demos at once (SW17–15 select, HEX7 = Lab number); `top_de2.v` shows all 32 bits on HEX7–0 and the forwarding signals on LEDG3–0 |
| Quartus II 9.0: `$readmemh` with a parameter file name (error 10853) | `fpga_de2/imem_q9.v` with the literal `riscvtest64.txt` |
| Memory inference changes the register-file timing (known from Lab 7) | `(* ramstyle = "logic" *)` on `regfile_dbg`, `dmem_dbg`, ROM in logic, `AUTO_RAM/ROM_RECOGNITION OFF` |
| Hold time on the generated CPU clock (known from Lab 7) | `cpu_board.v` re-samples the debounced STEP and `div[DIV]` on the falling edge of CLOCK_50; `OPTIMIZE_HOLD_TIMING "ALL PATHS"` – step mode exact (hold slack 0.268 ns) |
| No RISC-V binutils on EDA Playground, only Python 3.6 | own assembler `rvasm.py` (validated against `riscvtest.txt` and all golden-model results); `capture_output`/`text` replaced in `rand_test.py`/`mutate.py` |
| EDA Playground: no file download, ≈ 60 KB upload limit | code pack as one base64 `tar.xz`; results copied back as a compressed archive |
| A first attempt of the M16 program had a branch offset of 2044 (bit 11 = 0) and did not kill M16 | corrected to 511 nops → offset 2052 (0x804) |

## 9. Conclusion

The pipelined RISC-V processor was built from blocks that were each proven by self-checking tests and assembled in nine steps, each step checked cycle by cycle against a model written independently of the Verilog. The table of all programs on all processors shows exactly which hazard each block removes. The complete processor passes the directed programs and 200 constrained-random programs, and the mutation analysis showed that unit and system tests complement each other (each alone misses 2–3 of 18 errors, together they kill all); my extra check in `tb_controller` closed the gap for M13, and M16 can only be detected with a larger instruction memory. On the DE2 the processor behaved exactly like `tb_board` in step and run mode at the first attempt, because the FPGA-specific fixes of Lab 7 (logic memories, re-sampled clock sources) were applied from the start.
