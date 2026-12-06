# Lab06 — Design of a Multicycle MIPS Microprocessor on an FPGA Kit

**Status:** In Progress · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, Icarus Verilog

## 1. Objectives

- Build the multicycle MIPS processor (DDCA ch. 7.4) from tested building blocks with one unified instruction/data memory.
- Grow the datapath step by step (fetch → R-type/`addi` → `lw`/`sw` → `beq`/`j`) and verify each step.
- Design the main controller as a finite state machine and integrate the complete processor.
- Run the processor on the FPGA kit and extend it in a final project.

## 2. Lab exercises

| Exercise | Title |
|---|---|
| 0 | Tools, Design Flow and the FPGA Kit |
| 1 | Multiplexers, Sign Extension and Shift Left 2 |
| 2 | Registers: flopr and flopenr |
| 3 | ALU and ALU Decoder |
| 4 | Register File |
| 5 | Unified Instruction / Data Memory |
| 6 | Datapath Step 1: the Fetch Path |
| 7 | Datapath Step 2: R-type and addi |
| 8 | Datapath Step 3: lw / sw, then beq / j |
| 9 | The Main Controller FSM and the Controller |
| 10 | The Complete Multicycle Processor: Integration |
| 11 | The Multicycle Processor on the FPGA Kit |
| 12 | Project: Extend and Verify the Processor |

The remaining sections (design specifications, methodology, source code, simulation procedure and results, hardware results, problems and solutions, conclusion) will be added as the exercises are completed. Files go into `src/`, `testbench/`, `simulation/`, `evidence/` and `report/`.
