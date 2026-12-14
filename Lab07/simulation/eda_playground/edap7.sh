#!/bin/bash
# edap7.sh - Lab 7 (pipelined MIPS) on EDA Playground: ./run_lab.sh + the Procedure experiments
#   bash edap7.sh <1..13|bne>      waveforms are printed as tables with ext/vcdsel.py (from the VCD files)
cd "$(dirname "$0")"; mkdir -p sim logs sim/mut
S="src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/regfile.v src/alu.v src/maindec.v src/aludec.v src/imem.v src/dmem.v"
q() { grep -v "VCD info\|\$finish\|finish called\|readmem"; }
say() { echo; echo "\$ $*"; }
W() { echo "--- waveform (VCD) $1"; python3 ext/vcdsel.py "$@"; }
sw() { echo "$S" | sed "s|src/$1|$2|"; }           # source list with one file replaced
G="python3 prog/mipsgold.py"
sys() { # $1 define, $2 program dir, $3 = extra design files, $4 = source list (optional)
        local L="${4:-$S}"; iverilog -g2005 -D$1 -o sim/sys_$1 tb/tb_lab.v $L src/controller.v src/top.v $3 \
        && vvp -n sim/sys_$1 +dir=sim/$2 +trace | q; }
case "$1" in
 1) say "./run_lab.sh 1"; bash run_lab.sh 1
    W logs/tb_flops.vcd 0 100000 clk reset en clear d q_r q_en q_rc q_enc
    say "step 5: flopenrc with clear tested before en (ext/mut/flopenrc_clrfirst.v)"
    iverilog -g2005 -o sim/mut/flops tb/tb_flops.v $(sw flopenrc.v ext/mut/flopenrc_clrfirst.v) && vvp -n sim/mut/flops | q ;;
 2) say "./run_lab.sh 2"; bash run_lab.sh 2
    say "step 4: signext replaced by zero extension (ext/mut/signext_zero.v)"
    iverilog -g2005 -o sim/mut/misc tb/tb_misc.v $(sw signext.v ext/mut/signext_zero.v) && vvp -n sim/mut/misc | q ;;
 3) say "./run_lab.sh 3"; bash run_lab.sh 3
    W logs/tb_regfile.vcd 350000 372000 clk we3 a1 a3 wd3 rd1
    say "step 5: slt without the overflow correction (ext/mut/alu_noovf.v)"
    iverilog -g2005 -o sim/mut/alu tb/tb_alu.v $(sw alu.v ext/mut/alu_noovf.v) && vvp -n sim/mut/alu | q > sim/mut/alu.log
    head -9 sim/mut/alu.log; echo "  ... $(grep -c '^FAIL f' sim/mut/alu.log) FAIL lines, by operation:"; grep '^FAIL f' sim/mut/alu.log | cut -c6-11 | sort | uniq -c; tail -2 sim/mut/alu.log ;;
 4) say "./run_lab.sh 4"; bash run_lab.sh 4
    W sim/tb_controller.vcd 0 120000 clk opD FlushE RegWriteE RegWriteM RegWriteW MemtoRegE MemtoRegW ALUControlE ;;
 5) say "./run_lab.sh 5"; bash run_lab.sh 5
    W sim/lab05/wave.vcd 0 80000 clk reset PCF InstrF PCPlus4F ;;
 6) say "./run_lab.sh 6"; bash run_lab.sh 6
    W sim/lab06/wave.vcd 0 150000 clk InstrF InstrD rsD rtD rdD RD1D RD2D SignImmD ;;
 7) say "./run_lab.sh 7"; bash run_lab.sh 7
    W sim/lab07/wave.vcd 0 160000 clk InstrD ALUSrcE RegDstE SignImmE SrcBE ALUOutE WriteRegE
    say "step 4: RegDst multiplexer with rd and rt swapped (ext/mut/execute_rdswap.v)"
    iverilog -g2005 -o sim/mut/l7 tb/tb_lab07_execute.v $S ext/mut/execute_rdswap.v && vvp -n sim/mut/l7 | q ;;
 8) say "./run_lab.sh 8"; bash run_lab.sh 8
    W sim/forward/wave.vcd 20000 120000 clk tb_lab.cycle dp.InstrD dp.rsE dp.RD1E dp.ALUOutM dp.ResultW WriteRegW
    $G prog/nohazard.asm sim/nohazard > /dev/null
    say "step 5: register file written with WriteRegE instead of WriteRegW (ext/mut/datapath08_wrE.v), nohazard.asm"
    sys LAB8 nohazard "ext/mut/datapath08_wrE.v steps/lab08_memwb/mips.v" | grep -E "ERROR|expected|PASS|FAIL" | head -10 ;;
 9) say "./run_lab.sh 9"; bash run_lab.sh 9
    $G prog/forward.asm sim/forward > /dev/null
    sys LAB9 forward "steps/lab09_forward/datapath.v steps/lab09_forward/hazard.v steps/lab09_forward/mips.v" > /dev/null
    W sim/forward/wave.vcd 30000 120000 tb_lab.cycle dp.InstrD h.ForwardAE h.ForwardBE dp.SrcAE dp.ALUOutM dp.ResultW
    say "step 5: forwarding priority reversed, Writeback first (ext/mut/hazard09_wfirst.v), forward.asm"
    sys LAB9 forward "steps/lab09_forward/datapath.v ext/mut/hazard09_wfirst.v steps/lab09_forward/mips.v" | grep -E "ERROR|expected|PASS|FAIL" | head -8 ;;
 10) say "./run_lab.sh 10"; bash run_lab.sh 10
    $G prog/loaduse.asm sim/loaduse > /dev/null
    sys LAB10 loaduse "steps/lab10_stall/datapath.v steps/lab10_stall/hazard.v steps/lab10_stall/mips.v" > /dev/null
    W sim/loaduse/wave.vcd 70000 130000 tb_lab.cycle PCF dp.InstrD h.StallF h.StallD h.FlushE c.MemtoRegE h.ForwardAE h.ForwardBE ;;
 11) say "./run_lab.sh 11"; bash run_lab.sh 11
    $G prog/mipstest.asm sim/mipstest > /dev/null
    sys LAB11 mipstest "src/datapath.v src/hazard.v src/mips.v" > /dev/null
    W sim/mipstest/wave.vcd 70000 230000 tb_lab.cycle PCF dp.InstrD h.StallD h.FlushD h.FlushE h.ForwardAD h.ForwardBD EqualD PCSrcD dp.SrcAD dp.SrcBD
    say "step 5: my program ext/sum10.asm (sum 1..10)"; cat ext/sum10.asm
    $G ext/sum10.asm sim/sum10; cat sim/sum10/trace.txt | head -12
    sys LAB11 sum10 "src/datapath.v src/hazard.v src/mips.v" | tail -4 ;;
 12) say "./run_lab.sh 12   (lab12_faults.sh + verilator lint)"; bash run_lab.sh 12
    say "Exercises 1 and 2: ext/lab12_ext.sh (+ my program t5_mine, + fault F10)"; cat ext/t5_mine.asm; bash ext/lab12_ext.sh ;;
 bne) say "Exercise 3: bne - unit test of ext_bne/maindec.v and ext_bne/controller.v"
    B=$(echo "$S" | sed "s|src/maindec.v|ext_bne/maindec.v|")
    iverilog -g2005 -o sim/tb_bne ext_bne/tb_bne.v $B ext_bne/controller.v && vvp -n sim/tb_bne | q
    say "regression on the processor with bne (golden model: mipsgold.py --ext)"
    for p in mipstest forward loaduse t1_forward t2_lwstall t3_branch t4_program t5_mine sum10 t6_bne; do
      a=prog/$p.asm; [ -f $a ] || a=ext/$p.asm; $G $a sim/$p --ext > sim/$p.sum
      r=$(iverilog -g2005 -DLAB11 -o sim/sys_bne tb/tb_lab.v $B ext_bne/controller.v src/top.v src/datapath.v src/hazard.v src/mips.v && vvp -n sim/sys_bne +dir=sim/$p | q | grep -E "^PASS|^FAIL" | head -1)
      printf "  %-12s %-48s %s\n" $p "$(cat sim/$p.sum)" "$r"; done
    say "t6_bne trace"; cat sim/t6_bne/trace.txt
    vvp -n sim/sys_bne +dir=sim/t6_bne +trace | q | tail -3 ;;
 13) say "./run_lab.sh 13   (tb_cpu_board, original fpga/cpu_board.v)"; bash run_lab.sh 13
    say "the same test with my DE2 cpu_board (step and div sampled on the falling edge of the board clock)"
    B="fpga/mips_dbg.v fpga/datapath_dbg.v fpga/regfile_dbg.v fpga/dmem_dbg.v fpga/debounce.v fpga/hex7seg.v"
    iverilog -g2005 -o sim/board_de2 tb/tb_cpu_board.v fpga_de2/cpu_board_de2.v $B $S src/controller.v src/hazard.v \
      && vvp -n sim/board_de2 | q | tail -12 ;;
esac
exit 0
