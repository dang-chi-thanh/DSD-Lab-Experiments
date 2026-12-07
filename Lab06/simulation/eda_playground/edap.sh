#!/bin/bash
# edap.sh - run the Lab 6 simulations on EDA Playground (Icarus Verilog 12, run.bash)
#   bash edap.sh <step>   step = all | 0..12 ; WAVE=<vcd name> copies sim/<name>.vcd to ../dump.vcd (EPWave)
cd "$(dirname "$0")"; mkdir -p sim
S=../src; F=../fpga; T=../tb; X=../ext_jal
CORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v $S/mem.v"
XCORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v"
q() { grep -v "VCD info\|finish called\|WARNING"; }
say() { echo; echo "\$ $*"; }
# tb_top on one assembled program with a given CPU file list:  topprog <progdir> <files...>
topprog() { p=$1; shift; mkdir -p sim/run_$p; ( cd sim/run_$p && cp ../../prog/$p/memfile.dat ../../prog/$p/cpu_*.tv . 2>/dev/null; \
            cp ../../ext_jal/prog/$p/memfile.dat ../../ext_jal/prog/$p/cpu_*.tv . 2>/dev/null; \
            iverilog -I ../$T -o tb_top.vvp "$@" && vvp -n tb_top.vvp +cov | q ); }
case $1 in
  all) sh run_lab.sh all ;;
  lint) OCPU="$S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/datapath.v $CORE"
      say "verilator --lint-only -Wall --top-module top   (original CPU, Lab Exercise 10)"
      ( cd sim && verilator --lint-only -Wall --top-module top $OCPU && echo "lint: 0 warnings" )
      say "verilator --lint-only -Wall --top-module top   (jal CPU, Lab Exercise 12)"
      ( cd sim && verilator --lint-only -Wall --top-module top $S/top.v $X/src/mips.v $X/src/controller.v $X/src/maindec.v $X/src/datapath.v $CORE && echo "lint: 0 warnings" )
      say "verilator --lint-only -Wall --top-module cpu_board   (jal CPU in the FPGA wrapper)"
      ( cd sim && verilator --lint-only -Wall --top-module cpu_board $F/cpu_board.v $X/fpga/mips_dbg.v $X/fpga/datapath_dbg.v $F/regfile_dbg.v $F/mem_dbg.v $F/debounce.v $X/src/maindec.v $XCORE && echo "lint: 0 warnings" ) ;;
  0)  say "./run_lab.sh 11   (tb_lab_demos, LAB = 0 line)"; ( cd sim; cp ../prog/main/memfile.dat .
      iverilog -I $T -o tb_lab_demos.vvp $T/tb_lab_demos.v $F/lab_demos.v $S/mux4.v $S/flopenr.v $S/alu.v $S/regfile.v $S/mem.v $S/maindec.v && vvp -n tb_lab_demos.vvp | q ) ;;
  1|2|3|4|6|7|8|9) say "./run_lab.sh $1"; sh run_lab.sh $1 ;;
  5)  say "cd prog; python3 asm.py memfile.asm main"; ( cd prog && python3 asm.py memfile.asm main && cat main/memfile.dat | head -18 | paste - - - - - - )
      say "./run_lab.sh 5"; sh run_lab.sh 5 ;;
  10) say "./run_lab.sh 10"; sh run_lab.sh 10
      say "cd sim && vvp -n tb_top.vvp +cov"; ( cd sim && vvp -n tb_top.vvp +cov | q )
      say "B4: maindec.v -> bug/maindec_bug1.v (S8 has PCSrc = 00), rerun tb_top"
      ( cd sim && iverilog -I $T -o tb_top_b1.vvp $T/tb_top.v $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v ../bug/maindec_bug1.v $S/datapath.v $CORE && vvp -n tb_top_b1.vvp | q | head -8 )
      say "Exercise 1: datapath.v -> bug/datapath_bug2.v (IR without enable), rerun tb_top"
      ( cd sim && iverilog -I $T -o tb_top_b2.vvp $T/tb_top.v $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v $S/maindec.v ../bug/datapath_bug2.v $CORE && vvp -n tb_top_b2.vvp | q | head -8 ) ;;
  11) say "./run_lab.sh 11"; sh run_lab.sh 11 ;;
  12) JCPU="$S/top.v $X/src/mips.v $X/src/controller.v $X/src/maindec.v $X/src/datapath.v $XCORE"
      say "cd ext_jal/prog; python3 asm.py jal_test.asm jal"; ( cd ext_jal/prog && python3 asm.py jal_test.asm jal )
      say "unit tests of the changed modules: tb_maindec, tb_controller (jal)"
      ( cd sim && iverilog -o x_maindec.vvp $X/tb/tb_maindec.v $X/src/maindec.v && vvp -n x_maindec.vvp | q
        iverilog -o x_ctrl.vvp $X/tb/tb_controller.v $X/src/controller.v $X/src/maindec.v $S/aludec.v && vvp -n x_ctrl.vvp | q )
      JT="../../ext_jal/tb/tb_top.v ../../ext_jal/tb/mips_monitor.v ../../src/top.v ../../ext_jal/src/mips.v ../../ext_jal/src/controller.v"
      JC="../../src/flopr.v ../../src/flopenr.v ../../src/mux2.v ../../src/mux3.v ../../src/mux4.v ../../src/sl2.v ../../src/signext.v ../../src/alu.v ../../src/aludec.v ../../src/regfile.v ../../src/mem.v"
      for p in jal main memtest rtype fpga; do say "tb_top +cov  program prog/$p  (jal CPU)"; topprog $p $JT ../../ext_jal/src/maindec.v ../../ext_jal/src/datapath.v $JC; done
      for b in 1 2 3; do
        case $b in 1) M=../../ext_jal/bug/maindec_jal_bug1.v; D=../../ext_jal/src/datapath.v; W="maindec: JAL RegDst = 00";;
                   2) M=../../ext_jal/src/maindec.v; D=../../ext_jal/bug/datapath_jal_bug2.v; W="datapath: WD3 = ALUOut instead of PC";;
                   3) M=../../ext_jal/bug/maindec_jal_bug3.v; D=../../ext_jal/src/datapath.v; W="maindec: JAL PCSrc = 01";; esac
        say "BUG $b ($W)"
        ( cd sim && iverilog -o xb$b.vvp $X/tb/tb_maindec.v ${M#../} && vvp -n xb$b.vvp | q | grep -E "ERROR|FSM" | head -3 | sed 's/^/  tb_maindec: /' )
        topprog jal $JT $M $D $JC 2>&1 | grep -E "ERROR|ASSERT|PASS|FAIL" | head -4 | sed 's/^/  tb_top: /'
      done
      say "tb_cpu_board_jal (FPGA wrapper, program prog/jal)"
      ( cd sim && iverilog -o x_board.vvp $X/tb/tb_cpu_board_jal.v $F/cpu_board.v $X/fpga/mips_dbg.v $X/fpga/datapath_dbg.v $F/regfile_dbg.v $F/mem_dbg.v $F/debounce.v $X/src/maindec.v $XCORE && vvp -n x_board.vvp | q ) ;;
esac
[ -n "$WAVE" ] && cp sim/$WAVE.vcd ../dump.vcd && echo "(waveform: sim/$WAVE.vcd -> EPWave)"
exit 0
