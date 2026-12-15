# run.bash - DSD Lab 8 (Pipelined RISC-V) on EDA Playground - Dang Chi Thanh EEEEIU23023
# Icarus Verilog 12.0 + Python 3.6. The code pack is in pk_b64.txt (tar.xz, base64).
# asm.sh -> tools/rvasm.py (no riscv binutils here). Lab Exercise 18 (optional) is not run.
mkdir -p w && cd w
tr -d '\r' < ../pk_b64.txt | base64 -d | xz -d | tar x
mkdir -p sim logs
cp tests/riscvtest.txt riscvtest.txt
cp fpga/riscvtest64.txt riscvtest64.txt
LIB=$(ls src/*.v | grep -v "riscv.v\|top.v")
CORE="$LIB src/riscv.v src/top.v"
pass=0; fail=0
result() { if grep -q "^PASS" "$1"; then pass=$((pass+1)); grep "^PASS" "$1" | sed 's/^/  /';
           else fail=$((fail+1)); echo "  FAIL  $1"; fi; }
echo "=== Lab 1-6: unit tests of the building blocks ==="
for t in tb_flops tb_mux tb_extend tb_alu tb_regfile tb_mem tb_decoders tb_controller tb_hazard; do
  iverilog -g2005 -Wall -s $t -o sim/$t tb/$t.v $CORE 2>/dev/null
  vvp -n sim/$t > logs/$t.log 2>&1; result logs/$t.log
done
echo "=== test programs: assemble + golden model ==="
for t in riscvtest riscvtest_nops riscvtest_fwd riscvtest_br t1_forward t2_lwstall t3_branch; do
  mkdir -p sim/$t; sh tools/asm.sh tests/$t.s sim/$t/prog.hex 2>/dev/null
  python3 tools/rvgold.py sim/$t/prog.hex sim/$t | sed 's/^/  /'
done
cmp -s sim/riscvtest/prog.hex riscvtest.txt && echo "  assembler output = tests/riscvtest.txt (21 words)"
python3 tools/step_expect.py tests/riscvtest.txt | sed 's/^/  /'
echo "=== Lab 7-11: steps 1-5 (partial pipelines) ==="
for n in 1 2 3 4 5; do
  f=$(ls steps/step${n}_*.v)
  iverilog -g2005 -s tb_step$n -o sim/tb_step$n tb/tb_step$n.v $f $LIB
  vvp -n sim/tb_step$n > logs/tb_step$n.log 2>&1; result logs/tb_step$n.log
done
echo "=== Lab 12-15: steps 6-9, every core with every program ==="
iverilog -g2005 -DDUT=step6_top -s tb_top -o sim/tb_step6 tb/tb_top.v steps/step6_writeback.v $LIB
iverilog -g2005 -DDUT=step7_top -s tb_top -o sim/tb_step7 tb/tb_top.v steps/step7_forward.v steps/forward.v $LIB
iverilog -g2005 -DDUT=step8_top -s tb_top -o sim/tb_step8 tb/tb_top.v steps/step8_stall.v steps/hazard_ls.v steps/forward.v $LIB
iverilog -g2005 -s tb_top -o sim/tb_top tb/tb_top.v $CORE
printf "  %-16s %-8s %-8s %-8s %-8s\n" program step6 step7 step8 "step9(top)"
for t in riscvtest_nops riscvtest_fwd t1_forward riscvtest_br t2_lwstall riscvtest t3_branch; do
  line=$(printf "  %-16s" $t)
  for c in step6 step7 step8 top; do
    vvp -n sim/tb_$c +dir=sim/$t > logs/${c}_$t.log 2>&1
    if grep -q "^PASS" logs/${c}_$t.log; then line="$line PASS    "; else line="$line fail    "; fi
  done
  echo "$line"
done
for t in riscvtest t1_forward t2_lwstall t3_branch; do result logs/top_$t.log; done
vvp -n sim/tb_top +dir=sim/riscvtest +trace +vcd > logs/riscvtest_trace.log 2>&1; cp sim/riscvtest/wave.vcd logs/wave_top_riscvtest.vcd
iverilog -g2005 -s testbench -o sim/testbench tb/testbench.v $CORE
vvp -n sim/testbench > logs/testbench.log 2>&1; grep "Simulation" logs/testbench.log | sed 's/^/  textbook testbench: /'
# traces and waveforms asked for in Lab Exercises 12-15
vvp -n sim/tb_step6 +dir=sim/riscvtest_nops +trace > logs/trace_step6_nops.log 2>&1
vvp -n sim/tb_step6 +dir=sim/riscvtest +trace > logs/trace_step6_riscvtest.log 2>&1
vvp -n sim/tb_step7 +dir=sim/riscvtest_fwd +trace +vcd > logs/trace_step7_fwd.log 2>&1; cp sim/riscvtest_fwd/wave.vcd logs/wave_step7_fwd.vcd
vvp -n sim/tb_step7 +dir=sim/t1_forward +trace +vcd > logs/trace_step7_t1.log 2>&1; cp sim/t1_forward/wave.vcd logs/wave_step7_t1.vcd
vvp -n sim/tb_step7 +dir=sim/riscvtest_br > logs/step7_br.log 2>&1
vvp -n sim/tb_step8 +dir=sim/t2_lwstall +trace +vcd > logs/trace_step8_t2.log 2>&1; cp sim/t2_lwstall/wave.vcd logs/wave_step8_t2.vcd
vvp -n sim/tb_top +dir=sim/riscvtest +trace > logs/trace_top_riscvtest.log 2>&1
vvp -n sim/tb_top +dir=sim/t3_branch +trace +vcd > logs/trace_top_t3.log 2>&1; cp sim/t3_branch/wave.vcd logs/wave_top_t3.vcd
echo "=== Lab 17: FPGA wrapper ==="
FPGA="fpga/imem_rom.v fpga/debounce.v fpga/hex7seg.v fpga/regfile_dbg.v fpga/dmem_dbg.v fpga/datapath_dbg.v fpga/riscv_dbg.v fpga/cpu_board.v"
FLIB=$(ls src/*.v | grep -v "riscv.v\|top.v\|regfile.v\|dmem.v\|datapath.v\|imem.v")
iverilog -g2005 -s tb_board -o sim/tb_board tb/tb_board.v $FPGA $FLIB
vvp -n sim/tb_board > logs/tb_board.log 2>&1; result logs/tb_board.log
iverilog -g2005 -s tb_demos -o sim/tb_demos tb/tb_demos.v fpga/lab_demos.v $LIB
vvp -n sim/tb_demos > logs/tb_demos.log 2>&1; result logs/tb_demos.log
echo "=== DE2 port (my files): same board testbench + lint of both top levels ==="
DE2="fpga_de2/imem_q9.v fpga/debounce.v fpga/hex7seg.v fpga_de2/regfile_dbg.v fpga_de2/dmem_dbg.v fpga/datapath_dbg.v fpga/riscv_dbg.v fpga_de2/cpu_board.v"
mkdir -p de2 && cd de2 && cp ../riscvtest64.txt . && mkdir -p logs
iverilog -g2005 -s tb_board -o tb_board_de2 ../tb/tb_board.v $(for f in $DE2 $FLIB; do echo ../$f; done)
vvp -n tb_board_de2 > ../logs/tb_board_de2.log 2>&1; cd ..
grep "^PASS\|^FAIL" logs/tb_board_de2.log | sed 's/^/  DE2 cpu_board: /'
iverilog -g2005 -Wall -s top_de2_lab -o sim/de2lab fpga_de2/top_de2_lab.v fpga/lab_demos.v fpga/debounce.v fpga/hex7seg.v src/flopenrc.v src/floprc.v src/extend.v src/alu.v src/maindec.v src/aludec.v > logs/de2_lint.log 2>&1 && echo "  top_de2_lab compiles"
iverilog -g2005 -Wall -s top_de2 -o sim/de2cpu fpga_de2/top_de2.v $DE2 $FLIB >> logs/de2_lint.log 2>&1 && echo "  top_de2 compiles"
echo "=== summary (without Lab 16 and Lab 18): $pass PASS, $fail FAIL ==="
echo "--- de2_lint.log (iverilog -Wall warnings) ---"; cat logs/de2_lint.log
echo "=== Lab 16: constrained-random tests and mutation analysis ==="
python3 tools/rand_test.py 200 | tee logs/rand_test.log | sed 's/^/  /'
cp sim/rand/r007/prog.s logs/r007_prog.s; mkdir -p x/r007; python3 tools/rvgold.py sim/rand/r007/prog.hex x/r007 > /dev/null; cp x/r007/trace.txt logs/r007_gold_trace.txt
vvp -n sim/tb_top +dir=sim/rand/r007 +trace > logs/trace_r007.log 2>&1
python3 tools/mutate.py > logs/mutate.log; tail -1 logs/mutate.log | sed 's/^/  /'
X=$PWD
mk() { rm -rf x/$1; mkdir -p x/$1/logs; cp -r src x/$1/src; cp riscvtest.txt riscvtest64.txt x/$1/; }
echo "=== experiments of the check questions / Part C ==="
# E3 (Lab 3 Q1): slt without overflow correction
mk e3; sed -i 's/sum\[31\] ^ v}/sum[31]}/' x/e3/src/alu.v; grep -c "sum\[31\]}" x/e3/src/alu.v | sed 's/^/  e3 patched lines: /'
(cd x/e3 && iverilog -g2005 -s tb_alu -o tb_alu $X/tb/tb_alu.v src/*.v && vvp -n tb_alu > $X/logs/e3_tb_alu.log 2>&1)
iverilog -g2005 -s tb_top -o x/e3/tb_top tb/tb_top.v x/e3/src/*.v
for t in riscvtest riscvtest_nops riscvtest_fwd riscvtest_br t1_forward t2_lwstall t3_branch; do
  printf "%-16s " $t; vvp -n x/e3/tb_top +dir=sim/$t | grep "^PASS\|^FAIL\|ERROR" | head -2; done > logs/e3_programs.log 2>&1
n=0; for d in sim/rand/r*; do vvp -n x/e3/tb_top +dir=$d | grep -q "^PASS" || n=$((n+1)); done; echo "random programs failing: $n of 200" >> logs/e3_programs.log
tail -1 logs/e3_tb_alu.log | sed 's/^/  e3 tb_alu: /'; tail -1 logs/e3_programs.log | sed 's/^/  e3 /'
# E4 (Lab 4 Q1): register file written on the rising edge
mk e4; sed -i 's/always @(negedge clk)/always @(posedge clk)/' x/e4/src/regfile.v
(cd x/e4 && iverilog -g2005 -s tb_regfile -o tb_rf $X/tb/tb_regfile.v src/*.v && vvp -n tb_rf > $X/logs/e4_tb_regfile.log 2>&1)
L4=$(ls x/e4/src/*.v | grep -v "riscv.v\|top.v")
iverilog -g2005 -DDUT=step6_top -s tb_top -o x/e4/tb_step6 tb/tb_top.v steps/step6_writeback.v $L4
vvp -n x/e4/tb_step6 +dir=sim/riscvtest_nops +trace > logs/e4_step6_nops.log 2>&1
grep "^PASS\|^FAIL" logs/e4_tb_regfile.log logs/e4_step6_nops.log | sed 's/^/  e4 /'
# E12 (Lab 12 Q4): one nop removed after beq x4,x0,around
python3 - <<'PY'
s = open("tests/riscvtest_nops.s").read().split("\n")
i = [k for k, l in enumerate(s) if "beq  x4, x0, around" in l][0]
assert s[i + 1].strip().startswith("nop"); del s[i + 1]
open("tests/riscvtest_nops1.s", "w").write("\n".join(s))
PY
mkdir -p sim/e12; sh tools/asm.sh tests/riscvtest_nops1.s sim/e12/prog.hex; python3 tools/rvgold.py sim/e12/prog.hex sim/e12 | sed 's/^/  e12 gold: /'
vvp -n sim/tb_step6 +dir=sim/e12 +trace > logs/e12_step6_nops1.log 2>&1; vvp -n sim/tb_top +dir=sim/e12 > logs/e12_top_nops1.log 2>&1
cp tests/riscvtest_nops1.s logs/; grep "^PASS\|^FAIL" logs/e12_*.log | sed 's/^/  e12 /'
# E16.1: ForwardAE = 2'b10 changed to 2'b00
mk e16a; sed -i "s/if      ((Rs1E == RdM) \& RegWriteM) ForwardAE = 2'b10;/if      ((Rs1E == RdM) \& RegWriteM) ForwardAE = 2'b00;/" x/e16a/src/hazard.v
iverilog -g2005 -s tb_top -o x/e16a/tb_top tb/tb_top.v x/e16a/src/*.v
vvp -n x/e16a/tb_top +dir=sim/riscvtest > logs/e16a_riscvtest.log 2>&1; vvp -n x/e16a/tb_top +dir=sim/t1_forward > logs/e16a_t1_forward.log 2>&1
(cd x/e16a && iverilog -g2005 -s testbench -o tbook $X/tb/testbench.v src/*.v && vvp -n tbook > $X/logs/e16a_testbench.log 2>&1)
grep -h "^PASS\|^FAIL\|Simulation" logs/e16a_*.log | head -3 | sed 's/^/  e16a /'
# E16.2: stall condition without (Rs2D == RdE)
mk e16b; sed -i 's/((Rs1D == RdE) | (Rs2D == RdE))/(Rs1D == RdE)/' x/e16b/src/hazard.v
iverilog -g2005 -s tb_top -o x/e16b/tb_top tb/tb_top.v x/e16b/src/*.v
for t in riscvtest riscvtest_nops riscvtest_fwd riscvtest_br t1_forward t2_lwstall t3_branch; do
  printf "%-16s " $t; vvp -n x/e16b/tb_top +dir=sim/$t | grep "^PASS\|^FAIL\|ERROR" | head -2; done > logs/e16b_programs.log 2>&1
n=0; f=""; for d in sim/rand/r*; do vvp -n x/e16b/tb_top +dir=$d | grep -q "^PASS" || { n=$((n+1)); f="$f ${d##*/}"; }; done
echo "random programs failing: $n of 200:$f" >> logs/e16b_programs.log; tail -1 logs/e16b_programs.log | cut -c1-80 | sed 's/^/  e16b /'
# E16.3: tb_controller drives ZeroE = 0 for a beq -> M13 killed by the unit test
python3 - <<'PY'
p = "tb/tb_controller.v"; s = open(p).read()
old = "    if (errors == 0) $display(\"PASS tb_controller\");"
new = ("    // not-taken beq (ZeroE = 0): PCSrcE must stay 0 (kills mutant M13: PCSrcE = BranchE | JumpE)\n"
       "    @(negedge clk) instrD = 32'h00020463; ZeroE = 0;\n"
       "    @(negedge clk) instrD = 32'h00000013; #1\n"
       "    $display(\"beq in Execute with ZeroE=0: PCSrcE=%b (must be 0, branch not taken)\", PCSrcE);\n"
       "    if (PCSrcE !== 0) errors = errors + 1;\n" + old)
assert s.count(old) == 1; open(p, "w").write(s.replace(old, new)); open("logs/tb_controller_m13.v", "w").write(s.replace(old, new))
PY
iverilog -g2005 -s tb_controller -o sim/tb_controller2 tb/tb_controller.v $CORE && vvp -n sim/tb_controller2 > logs/tb_controller_m13.log 2>&1
mk m13; sed -i 's/(BranchE \& ZeroE) | JumpE/BranchE | JumpE/' x/m13/src/controller.v
iverilog -g2005 -s tb_controller -o x/m13/tbc tb/tb_controller.v x/m13/src/*.v && vvp -n x/m13/tbc > logs/tb_controller_on_m13.log 2>&1
grep -h "^PASS\|^FAIL" logs/tb_controller_m13.log logs/tb_controller_on_m13.log | sed 's/^/  e16c /'
python3 tools/mutate.py > logs/mutate_m13.log; tail -1 logs/mutate_m13.log | sed 's/^/  e16c /'
# E16.4: program for mutant M16 (branch offset 2052 > 2047) needs > 64 words of instruction memory
python3 - <<'PY'
L = ["# t6_m16.s - detects mutant M16 (B-type immediate bit 11 lost)",
     "# beq at 0x004 jumps +2052 = 0x804 (imm[11] = 1) to far = 0x808; without bit 11 the offset is 4",
     "main:   addi x1, x0, 1", "        beq  x0, x0, far        # taken, offset +2052", "        addi x1, x0, 2          # wrong path: flushed (reached by M16)"]
L += ["        nop"] * 511
L += ["far:    addi x2, x0, 3          # 0x808", "        sw   x2, 100(x0)", "done:   beq  x0, x0, done"]
open("tests/t6_m16.s", "w").write("\n".join(L) + "\n")
PY
mkdir -p sim/t6_m16; sh tools/asm.sh tests/t6_m16.s sim/t6_m16/prog.hex; echo "  e16d words: $(wc -l < sim/t6_m16/prog.hex)"
python3 tools/rvgold.py sim/t6_m16/prog.hex sim/t6_m16 | sed 's/^/  e16d gold: /'
vvp -n sim/tb_top +dir=sim/t6_m16 > logs/e16d_t6_64words.log 2>&1
mk e16d; sed -i 's/reg \[31:0\] RAM \[0:63\];/reg [31:0] RAM [0:1023];/; s/i < 64;/i < 1024;/; s/RAM\[a\[7:2\]\]/RAM[a[11:2]]/' x/e16d/src/imem.v
sed 's/for (i = 0; i < 64; i = i + 1) dut.imem.RAM/for (i = 0; i < 1024; i = i + 1) dut.imem.RAM/' tb/tb_top.v > x/e16d/tb_top1k.v
iverilog -g2005 -s tb_top -o x/e16d/tb_ok x/e16d/tb_top1k.v x/e16d/src/*.v
vvp -n x/e16d/tb_ok +dir=sim/t6_m16 > logs/e16d_t6_1k.log 2>&1
cp -r x/e16d/src x/e16d/srcm; sed -i "s/instr\[7\], instr\[30:25\], instr\[11:8\], 1'b0/1'b0, instr[30:25], instr[11:8], 1'b0/" x/e16d/srcm/extend.v
iverilog -g2005 -s tb_top -o x/e16d/tb_m16 x/e16d/tb_top1k.v x/e16d/srcm/*.v
vvp -n x/e16d/tb_m16 +dir=sim/t6_m16 > logs/e16d_t6_1k_m16.log 2>&1
for t in riscvtest t1_forward t2_lwstall t3_branch; do vvp -n x/e16d/tb_m16 +dir=sim/$t | grep "^PASS\|^FAIL" | sed "s/^/$t: /"; done > logs/e16d_m16_directed.log
cp tests/t6_m16.s logs/; grep -h "^PASS\|^FAIL" logs/e16d_t6_64words.log logs/e16d_t6_1k.log logs/e16d_t6_1k_m16.log | sed 's/^/  e16d /'
echo "=== done ==="
mkdir -p out; cp logs/*.log logs/*.s logs/*.txt logs/*.v out/ 2>/dev/null
tar cf - out | xz -9e > out.txz; echo "  archive: $(wc -c < out.txz) bytes"
echo "@@B64BEGIN"; base64 -w 150 out.txz; echo "@@B64END"
