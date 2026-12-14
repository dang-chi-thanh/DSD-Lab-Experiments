#!/bin/bash
# lint.sh - Lab Exercise 12, Lint: Verilator -Wall on the FPGA top levels
cd "$(dirname "$0")"
verilator --version
L="verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM -Wno-SYNCASYNCNET"
echo "\$ original top levels of the code pack (run_lab.sh 12)"
for t in top_de10lite top_basys3; do (cd fpga && $L --top-module $t $t.v cpu_board.v mips_dbg.v datapath_dbg.v regfile_dbg.v dmem_dbg.v debounce.v hex7seg.v ../src/*.v) && echo "lint $t: no warnings"; done
echo "\$ my DE2 top levels (same options, files of quartus_cpu/lab7_cpu.qsf and quartus_lab/lab7_lab.qsf)"
P="../src/controller.v ../src/hazard.v ../src/maindec.v ../src/aludec.v ../src/alu.v ../src/flopr.v ../src/flopenr.v ../src/floprc.v ../src/flopenrc.v ../src/mux2.v ../src/mux3.v ../src/adder.v ../src/sl2.v ../src/signext.v ../src/eqcmp.v"
(cd de2 && $L --top-module top_de2 top_de2.v cpu_board.v ../fpga/mips_dbg.v ../fpga/datapath_dbg.v regfile_dbg.v dmem_dbg.v imem_q9.v ../fpga/debounce.v ../fpga/hex7seg.v $P) && echo "lint top_de2: no warnings"
(cd de2 && $L --top-module top_de2_lab top_de2_lab.v ../fpga/lab_demos.v ../fpga/debounce.v ../fpga/hex7seg.v ../src/flopenrc.v ../src/adder.v ../src/mux3.v ../src/eqcmp.v ../src/alu.v ../src/maindec.v ../src/aludec.v) && echo "lint top_de2_lab: no warnings"
