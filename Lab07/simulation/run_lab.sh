#!/bin/sh
# run_lab.sh - Lab07 simulations in the repository layout (Icarus Verilog 12 + Python 3; Verilator for the lint)
#   sh simulation/run_lab.sh N      N = 1..13: ./run_lab.sh N of the code pack + the experiment of the Procedure
#   sh simulation/run_lab.sh bne    Lab Exercise 12, Exercise 3 (bne): unit test + regression of 10 programs
#   sh simulation/run_lab.sh lint   Lab Exercise 12, lint (verilator --lint-only -Wall)
# The scripts of the code pack expect the folder layout of the code pack. This script builds that layout in
# simulation/out/lab (copies of src/, testbench/ and the scripts, the same tree that was run on EDA Playground)
# and runs simulation/eda_playground/edap7.sh there. VCD files and logs appear in simulation/out/lab.
set -e
cd "$(dirname "$0")/.."
R=simulation/out/lab
rm -rf simulation/out
mkdir -p $R/ext $R/fpga_de2 $R/de2 $R/sim $R/logs
cp -r src/rtl $R/src; cp -r src/steps $R/steps; cp -r src/prog $R/prog; cp -r src/fpga $R/fpga
mkdir -p $R/tb; cp testbench/*.v $R/tb/
cp -r src/ext/. $R/ext/; cp simulation/eda_playground/lab12_ext.sh simulation/eda_playground/vcdsel.py $R/ext/
cp -r src/ext_bne $R/ext_bne; cp testbench/ext_bne/tb_bne.v $R/ext_bne/
cp src/fpga_de2/cpu_board.v $R/fpga_de2/cpu_board_de2.v
cp src/fpga_de2/*.v $R/de2/
cp src/prog/memfile.dat $R/
cp simulation/code_pack/run_lab.sh simulation/code_pack/lab12_faults.sh $R/
cp simulation/eda_playground/edap7.sh simulation/eda_playground/lint.sh $R/
chmod -R u+w $R; chmod +x $R/*.sh $R/ext/*.sh
cd $R
case "$1" in
  lint) bash lint.sh ;;
  "")   echo "usage: sh simulation/run_lab.sh 1..13 | bne | lint"; exit 1 ;;
  *)    bash edap7.sh "$1" ;;
esac
