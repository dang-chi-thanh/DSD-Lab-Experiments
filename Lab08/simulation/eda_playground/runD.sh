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
iverilog -g2005 -s tb_top -o sim/tb_top tb/tb_top.v $CORE
for t in riscvtest t1_forward t2_lwstall t3_branch; do mkdir -p sim/$t; sh tools/asm.sh tests/$t.s sim/$t/prog.hex; python3 tools/rvgold.py sim/$t/prog.hex sim/$t > /dev/null; done
X=$PWD
mk() { rm -rf x/$1; mkdir -p x/$1/logs; cp -r src x/$1/src; cp riscvtest.txt riscvtest64.txt x/$1/; }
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
python3 -c "
import sys; sys.path.insert(0,'tools'); import rvgold
w=[int(l,16) for l in open('sim/t6_m16/prog.hex')]; print('  e16d beq word %08x = %s' % (w[1], rvgold.disasm(w[1])))"
cat logs/e16d_t6_1k_m16.log | tail -5; cat logs/e16d_m16_directed.log
mkdir -p out; cp logs/e16d_* logs/t6_m16.s out/; cp sim/t6_m16/trace.txt out/t6_m16_gold_trace.txt
tar cf - out | xz -9e > out.txz; echo "  archive: $(wc -c < out.txz) bytes"
echo "@@B64BEGIN"; base64 -w 150 out.txz; echo "@@B64END"
