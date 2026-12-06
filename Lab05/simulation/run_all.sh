#!/bin/sh
# run_all.sh - every testbench of Lab 8 with Icarus Verilog (run from the Lab05 folder: sh simulation/run_all.sh)
R=src/rtl; T=testbench; P=src/prog
cd "$(dirname "$0")/.." || exit 1
mkdir -p simulation/out
run() { name=$1; shift; iverilog -g2005 -Wall -o simulation/out/$name.vvp "$@" 2> simulation/out/$name.warn && (cd simulation/out && vvp -n $name.vvp > $name.log; grep -E "PASS|FAIL|ERROR|Wrote|Timeout" $name.log | tail -2); }
cp $T/alu.tv $P/*.dat $P/*_trace.tv simulation/out/
echo "== Experiment 1: building blocks"
run tb_mux2     $R/mux2.v $T/tb_mux2.v
run tb_adder    $R/adder.v $T/tb_adder.v
run tb_signext  $R/signext.v $R/sl2.v $T/tb_signext.v
run tb_flopenr  $R/flopr.v $R/flopenr.v $T/tb_flopenr.v
run tb_regfile  $R/regfile.v $T/tb_regfile.v
run tb_alu      $R/alu.v $T/tb_alu.v
run tb_aludec   $R/aludec.v $T/tb_aludec.v
run tb_maindec  $R/maindec.v $T/tb_maindec.v
run tb_mem      $R/imem.v $R/dmem.v $T/tb_mem.v
echo "== Experiment 2: controller"
run tb_controller $R/maindec.v $R/aludec.v $R/controller.v $T/tb_controller.v
CPU="$R/mux2.v $R/adder.v $R/sl2.v $R/signext.v $R/flopenr.v $R/regfile.v $R/alu.v $R/aludec.v $R/maindec.v $R/controller.v $R/datapath.v $R/mips.v $R/imem.v $R/dmem.v $R/top.v"
echo "== Experiment 3: datapath step by step"
run tb_fetch    $R/flopenr.v $R/adder.v $R/imem.v $R/fetch.v $T/tb_fetch.v
for p in prog_b_alu prog_c_mem prog_d_branch; do run tb_top_$p -P tb_top.PROG=\"$p\" $CPU $T/tb_top.v; done
echo "== Experiment 4: complete processor"
run tb_top_manual $CPU $T/tb_top_manual.v
for p in memfile fib; do run tb_top_$p -P tb_top.PROG=\"$p\" $CPU $T/tb_top.v; done
echo "== Experiment 5: DE2-115 top level (simulation of buttons, display, LEDs)"
run tb_lab8_top $CPU src/board/lab8_board.v src/board/lab8_top.v $T/tb_lab8_top.v
echo "== Experiment 6: bne and ori"
run tb_controller_x src/exp6/maindec.v src/exp6/aludec.v src/exp6/controller.v $T/tb_controller_x.v
EXT="$R/mux2.v $R/adder.v $R/sl2.v src/exp6/immext.v $R/flopenr.v $R/regfile.v $R/alu.v src/exp6/aludec.v src/exp6/maindec.v src/exp6/controller.v src/exp6/datapath.v src/exp6/mips.v $R/imem.v $R/dmem.v $R/top.v"
for p in test_ext lab6_prog1 lab6_prog2 memfile; do run tb_topx_$p -P tb_top.PROG=\"$p\" $EXT $T/tb_top.v; done
echo "== the base processor (without Experiment 6) cannot run bne:"
run tb_top_base_lab6 -P tb_top.PROG=\"lab6_prog1\" $CPU $T/tb_top.v
