# wave_memfile.do - ModelSim waveform of memfile.asm (Lab 5 report: one lw and one beq)
# Use:  ModelSim -> File -> Change Directory -> Lab05/simulation/out   then in the Transcript:  do ../wave_memfile.do
vlib work
vlog ../../src/rtl/mux2.v ../../src/rtl/adder.v ../../src/rtl/sl2.v ../../src/rtl/signext.v ../../src/rtl/flopenr.v \
     ../../src/rtl/regfile.v ../../src/rtl/alu.v ../../src/rtl/aludec.v ../../src/rtl/maindec.v ../../src/rtl/controller.v \
     ../../src/rtl/datapath.v ../../src/rtl/mips.v ../../src/rtl/imem.v ../../src/rtl/dmem.v ../../src/rtl/top.v ../../testbench/tb_top.v
vsim -novopt work.tb_top
radix hex
add wave -divider "clock / PC"
add wave /tb_top/clk /tb_top/reset
add wave /tb_top/dut/mips/dp/pc /tb_top/dut/mips/dp/instr
add wave -divider "control"
add wave /tb_top/dut/mips/c/regwrite /tb_top/dut/mips/c/regdst /tb_top/dut/mips/c/alusrc
add wave /tb_top/dut/mips/c/branch /tb_top/dut/mips/c/memwrite /tb_top/dut/mips/c/memtoreg
add wave /tb_top/dut/mips/c/alucontrol /tb_top/dut/mips/dp/zero /tb_top/dut/mips/c/pcsrc
add wave -divider "datapath"
add wave /tb_top/dut/mips/dp/srca /tb_top/dut/mips/dp/srcb /tb_top/dut/mips/dp/aluout
add wave /tb_top/dut/mips/dp/readdata /tb_top/dut/mips/dp/writereg /tb_top/dut/mips/dp/result
add wave /tb_top/dut/mips/dp/pcnext
run 200 ns
# beq $4, $0, around is executed from 100 ns to 110 ns, lw $2, 80($0) from 150 ns to 160 ns
wave zoom range 90ns 170ns
