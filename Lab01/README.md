# Lab01 — Basic Combinational Logic Circuits in FPGA using Verilog

**Status:** Completed · **Board:** Terasic DE2 (Cyclone II EP2C35F672C6) · **Tools:** Quartus II 9.0, ModelSim-Altera · **Report:** [PDF](report/EEEEIU23023_DangChiThanh_Lab1_Report.pdf)

## 1. Objectives

- Describe basic combinational circuits in Verilog with three modeling styles: dataflow, behavioral and gate-level/structural.
- Verify each model with a self-checking testbench in ModelSim.
- Implement the models on the DE2 board (switches as inputs, LEDs as outputs) and compare with the truth tables.

## 2. Design specifications

| Exp. | Circuit | Models | Inputs (DE2) | Outputs (DE2) |
|---|---|---|---|---|
| 1 | 7 logic gates (AND, OR, NOT, NAND, NOR, XOR, XNOR) | Dataflow, Behavioral, Gate-level | a = SW1, b = SW2 | AND = LEDG5, OR = LEDG4, NOT a = LEDG3, NAND = LEDG2, NOR = LEDG1, XOR = LEDG0, XNOR = LEDG6 |
| 2 | Half adder | Dataflow, Behavioral, Gate-level | A = SW1, B = SW2 | S = LEDG0, Cout = LEDG1 |
| 3 | Full adder | Dataflow, Behavioral (`case`), Structural | A = SW1, B = SW2, Cin = SW3 | S = LEDG0, Cout = LEDG1 |
| 4 | 4-bit ripple carry adder | Dataflow, Behavioral, Structural | A = SW3–0, B = SW7–4, Cin = SW8 | Sum = LEDG3–0, Cout = LEDG4 |
| 5 | 2:1 multiplexer | Dataflow, Behavioral, Structural | i0 = SW1, i1 = SW2, sel = SW3 | y = LEDG0 |
| 6 | 4:1 multiplexer | Dataflow, Behavioral, Structural | i0–i3 = SW0–3, s0 = SW4, s1 = SW5 | y = LEDG0 |
| 7 | 16:1 multiplexer from five 4:1 multiplexers | Structural | D0–D13 = SW0–13, D14 = KEY0, D15 = KEY1, S3–S0 = SW17–14 | y = LEDG0 |

In every top level the red LEDs mirror the switches (`assign LEDR = SW;`).

## 3. Design methodology

1. Write the truth table of each circuit.
2. Describe it three ways: continuous `assign` (dataflow), `always @(*)` with `if`/`case` (behavioral), and gate primitives or instantiated sub-modules (gate-level/structural). Larger circuits are built hierarchically (full adder → 4-bit adder, 4:1 mux → 16:1 mux).
3. Simulate every model against the full truth table, then synthesize the same module with a DE2 top level `lab1_exN` and test it on the board.

## 4. Source code description

```
src/ExN_<Circuit>/<Model>/<module>.v     circuit module
src/ExN_<Circuit>/<Model>/lab1_exN.v     DE2 top level (SW / KEY -> LEDG / LEDR)
testbench/ExN_<Circuit>/<Model>/tb_<module>.v   self-checking testbench
```

The 19 models (Ex1–Ex6: three styles each, Ex7: structural) use the same top-level ports, so one pin assignment file serves all.

## 5. Simulation procedure (ModelSim-Altera)

1. Create a project and add the circuit module(s) from `src/ExN_<Circuit>/<Model>/` and the matching `testbench/.../tb_<module>.v`.
2. Compile All, simulate `tb_<module>`, add the signals to the Wave window and `run -all`.
3. The transcript prints the truth table and `RESULT: PASSED` when every output is correct.

## 6. Simulation results

All 19 testbenches reported **PASSED**. Waveforms and transcripts: [`simulation/`](simulation).

![Ex4 simulation](simulation/Ex4_sim.png)

## 7. Hardware implementation results

1. Quartus II 9.0, device EP2C35F672C6; add the module(s) and `lab1_exN.v`, top-level entity `lab1_exN`.
2. Import `DE2_pin_assignments.csv`, set unused pins to *As input tri-stated*, compile, program with the `.sof` (USB-Blaster, JTAG).

All 19 models compiled with 0 errors and produced the expected LED outputs. Board photos: [`evidence/kit/`](evidence/kit); Flow Summary: [`evidence/compilation/`](evidence/compilation).

| Ex1 | Ex4 | Ex7 |
|---|---|---|
| ![Ex1](evidence/kit/Ex1_kit.jpg) | ![Ex4](evidence/kit/Ex4_kit.jpg) | ![Ex7](evidence/kit/Ex7_kit.jpg) |

## 8. Problems encountered and solutions

The reference code of the lab manual compiled but had errors, found by the testbenches (fixes are marked `[SUA]` in the sources):

| Exp. | Module | Problem | Fix |
|---|---|---|---|
| 1 | `allgate_BH` | `assign` inside an `always` block (not synthesizable) | removed `assign` |
| 1 | `lab1_ex1` | XNOR output not connected | added `LEDG[6]` |
| 3 | `full_adder_BH1` | missing `module` / `endmodule` | keywords added |
| 3 | `full_adder_BH1` | `case (A \| B \| Cin)` is a 1-bit OR, so the circuit acted as an OR gate | `case ({A,B,Cin})` |
| 3 | `full_adder_STRU` | port list `(a,b,cin,Cum,Carry)` did not match the declarations | `(A,B,Cin,Sum,Carry)` |
| 3 | `full_adder_STRU` | `or g5(Carry,x,y)` gives Carry = A ⊕ B | `or g5(Carry,y,z)` |
| 6 | `mux41beh_v1` | uses `s[0]` as the select MSB (swaps i1 and i2) | `mux41beh_v2` used instead |

The behavioral model of Ex4 and the structural model of Ex7 are not in the manual and were written for this lab.

## 9. Conclusion

All 19 models produced outputs identical to the truth tables in simulation and on the DE2. The three modeling styles are functionally equivalent, and careful verification is necessary: several errors in the reference code compiled without warnings but gave wrong results.
