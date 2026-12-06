#!/bin/sh
# run_all.sh - every testbench of Lab 4 with Icarus Verilog (run from the lab4 folder: sh sim/run_all.sh)
R=rtl; T=tb
cd "$(dirname "$0")/.." || exit 1
mkdir -p sim/out
cp $T/alu.tv prog/*.dat sim/out/
run() { name=$1; shift; iverilog -g2005 -Wall -o sim/out/$name.vvp "$@" 2> sim/out/$name.warn && (cd sim/out && vvp -n $name.vvp > $name.log; grep -E "PASS|FAIL" $name.log | tail -1) || echo "$name: COMPILE ERROR (see sim/out/$name.warn)"; }
echo "== Exp 1  PC register";        run tb_flopenr  $R/flopr.v $R/flopenr.v $T/tb_flopenr.v
echo "== Exp 2  adder";              run tb_adder    $R/adder.v $T/tb_adder.v
echo "== Exp 3  PC = PC + 4";        run tb_pc_inc   $R/flopenr.v $R/adder.v $R/pc_inc.v $T/tb_pc_inc.v
echo "== Exp 4  instruction memory"; run tb_imem     $R/imem.v $T/tb_imem.v
echo "== Exp 5  instruction fetch";  run tb_fetch    $R/flopenr.v $R/adder.v $R/pc_inc.v $R/imem.v $R/fetch.v $T/tb_fetch.v
echo "== Exp 6  mux, sign extension, shift"
run tb_mux2     $R/mux2.v $T/tb_mux2.v
run tb_signext  $R/signext.v $R/sl2.v $T/tb_signext.v
echo "== Exp 7  register file";      run tb_regfile  $R/regfile.v $T/tb_regfile.v
echo "== Exp 8  ALU";                run tb_alu      $R/alu.v $T/tb_alu.v
echo "== Exp 9  data memory";        run tb_dmem     $R/dmem.v $T/tb_dmem.v
echo "== Exp 10 register file + ALU"; run tb_rtype_dp $R/regfile.v $R/alu.v $R/mux2.v $R/rtype_dp.v $T/tb_rtype_dp.v
echo "== board top levels (simulated buttons and switches)"
run tb_boards $R/*.v board/lab4_board.v board/lab4_e1_top.v board/lab4_e3_top.v board/lab4_e5_top.v \
              board/lab4_e7_top.v board/lab4_e9_top.v board/lab4_e10_top.v $T/tb_boards.v
