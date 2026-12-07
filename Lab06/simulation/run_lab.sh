#!/bin/sh
# run_lab.sh - Lab06 simulations with Icarus Verilog, repository layout
#   sh simulation/run_lab.sh 7      one lab exercise (1..11)
#   sh simulation/run_lab.sh all    every testbench of the code pack (19, all PASS)
#   sh simulation/run_lab.sh 12     Lab Exercise 12: jal extension (unit tests, programs, bug injection, board wrapper)
# Simulations run in src/sim (the testbenches open ../prog/...); VCD files appear there.
cd "$(dirname "$0")/../src" || exit 1; mkdir -p sim; cd sim || exit 1
cp ../prog/main/memfile.dat ../prog/main/cpu_expected.tv ../prog/main/cpu_regs.tv ../prog/main/cpu_mem.tv ../../testbench/alu.tv .
S=../rtl; F=../fpga; T=../../testbench; X=../ext_jal; XT=../../testbench/ext_jal
CORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v $S/mem.v"
XCORE="$S/flopr.v $S/flopenr.v $S/mux2.v $S/mux3.v $S/mux4.v $S/sl2.v $S/signext.v $S/alu.v $S/aludec.v $S/regfile.v"
q() { grep -v "VCD info\|finish called\|WARNING"; }
run() { tb=$1; shift; echo "---- $tb"; iverilog -I $T -o $tb.vvp $T/$tb.v "$@" && vvp -n $tb.vvp | q; }
# tb_top (+cov) on an assembled program: topprog <dir with memfile.dat, cpu_*.tv> <cpu files, paths seen from sim/run_x>
topprog() { p=$1; shift; mkdir -p run_$(basename $p); ( cd run_$(basename $p) && cp ../$p/memfile.dat ../$p/cpu_*.tv . && \
            iverilog -o tb_top.vvp "$@" && vvp -n tb_top.vvp +cov | q ); }
lab() {
  case $1 in
    1)  run tb_mux2 $S/mux2.v; run tb_mux3 $S/mux3.v; run tb_mux4 $S/mux4.v
        run tb_signext_sl2 $S/signext.v $S/sl2.v ;;
    2)  run tb_flopr $S/flopr.v; run tb_flopenr $S/flopenr.v ;;
    3)  run tb_alu $S/alu.v; run tb_aludec $S/aludec.v ;;
    4)  run tb_regfile $S/regfile.v ;;
    5)  run tb_mem $S/mem.v ;;
    6)  run tb_dp_fetch $S/dp_fetch.v $CORE ;;
    7)  run tb_dp_rtype $S/dp_rtype.v $CORE ;;
    8)  run tb_dp_mem $S/dp_mem.v $CORE; run tb_dp_full $S/datapath.v $CORE ;;
    9)  run tb_maindec_manual $S/maindec.v; run tb_maindec $S/maindec.v
        run tb_controller $S/controller.v $S/maindec.v $S/aludec.v ;;
    10) run tb_top_manual $S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/datapath.v $CORE
        run tb_top $T/mips_monitor.v $S/top.v $S/mips.v $S/controller.v $S/maindec.v $S/datapath.v $CORE ;;
    11) run tb_lab_demos $F/lab_demos.v $S/mux4.v $S/flopenr.v $S/alu.v $S/regfile.v $S/mem.v $S/maindec.v
        run tb_cpu_board $F/cpu_board.v $F/mips_dbg.v $F/datapath_dbg.v $F/regfile_dbg.v $F/mem_dbg.v \
            $F/debounce.v $S/maindec.v $CORE ;;
    12) echo "---- golden model with jal"; ( cd $X/prog && python3 asm.py jal_test.asm jal )
        echo "---- tb_maindec (jal)";    iverilog -o x_maindec.vvp $XT/tb_maindec.v $X/rtl/maindec.v && vvp -n x_maindec.vvp | q
        echo "---- tb_controller (jal)"; iverilog -o x_ctrl.vvp $XT/tb_controller.v $X/rtl/controller.v $X/rtl/maindec.v $S/aludec.v && vvp -n x_ctrl.vvp | q
        JT="../$XT/tb_top.v ../$XT/mips_monitor.v ../$S/top.v ../$X/rtl/mips.v ../$X/rtl/controller.v"
        JC=$(echo $CORE | sed 's#\.\./rtl#../../rtl#g')
        for p in ext_jal/prog/jal prog/main prog/memtest prog/rtype prog/fpga; do
          echo "---- tb_top +cov, program $p (jal CPU)"; topprog ../$p $JT ../$X/rtl/maindec.v ../$X/rtl/datapath.v $JC; done
        for b in 1 2 3; do
          case $b in 1) M=$X/bug/maindec_jal_bug1.v; D=$X/rtl/datapath.v;;
                     2) M=$X/rtl/maindec.v;          D=$X/bug/datapath_jal_bug2.v;;
                     3) M=$X/bug/maindec_jal_bug3.v; D=$X/rtl/datapath.v;; esac
          echo "---- $(grep -h -o 'BUG [0-9]: [^/]*' $M $D | head -1)"
          iverilog -o xb$b.vvp $XT/tb_maindec.v $M && vvp -n xb$b.vvp | q | grep -E "ERROR|FSM" | head -3 | sed 's/^/  tb_maindec: /'
          topprog ../ext_jal/prog/jal $JT ../$M ../$D $JC 2>&1 | grep -E "ERROR|ASSERT|PASS|FAIL" | head -4 | sed 's/^/  tb_top: /'
        done
        echo "---- tb_cpu_board_jal (FPGA wrapper)"
        iverilog -o x_board.vvp $XT/tb_cpu_board_jal.v $F/cpu_board.v $X/fpga/mips_dbg.v $X/fpga/datapath_dbg.v \
            $F/regfile_dbg.v $F/mem_dbg.v $F/debounce.v $X/rtl/maindec.v $XCORE && vvp -n x_board.vvp | q ;;
  esac
}
if [ "$1" = all ]; then for n in 1 2 3 4 5 6 7 8 9 10 11; do echo "======== LAB $n"; lab $n; done; else lab $1; fi
