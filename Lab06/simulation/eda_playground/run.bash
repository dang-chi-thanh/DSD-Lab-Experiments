# run.bash - Lab 6 (Multicycle MIPS) on EDA Playground (Icarus Verilog 12.0, "Use run.bash")
#   uploaded files: bundle_a.txt / bundle_b.txt = the code pack + ext_jal as shell archives (make_bundles.py)
sed -i -e "s/\r//g" bundle_a.txt bundle_b.txt extras.txt   # files are stored with CR LF
bash bundle_a.txt > /dev/null    # unpack the code pack (src, tb, fpga, bug, scripts)
bash bundle_b.txt > /dev/null    # unpack prog/ and ext_jal/ (Lab Exercise 12)
cd lab && STEP=all && WAVE= bash edap.sh $STEP     # STEP = all | 0..12 | lint ; WAVE = vcd name for EPWave
# bash extras.txt   (from the top folder: the experiments of the Exercises)
