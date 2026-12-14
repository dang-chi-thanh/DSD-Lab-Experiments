# Lab07 on EDA Playground

Playground: `edaplayground.com/x/9cVP` (private) – Icarus Verilog 12.0 with **Use run.bash shell script**; Verilator v5.044 for the lint.

The code pack was uploaded as three files on the testbench side (the upload limit is about 60 KB per file):

| File | Content |
|---|---|
| `partA_b64.txt` | base64 of a `tar.xz` with `src/`, `tb/`, `prog/`, `steps/` of the code pack |
| `bundle7b.txt` | shell archive: `fpga/`, `fpga_de2/cpu_board_de2.v`, `ext/`, `ext_bne/`, `run_lab.sh`, `lab12_faults.sh`, `edap7.sh` |
| `de2lint.txt` | shell archive: my DE2 top levels (`de2/`) and `lint.sh` |

EDA Playground stores uploaded files with CR LF, so `run.bash` removes the CR first:

```sh
rm -rf lab
sed -i "s/\r$//" partA_b64.txt bundle7b.txt de2lint.txt
base64 -d partA_b64.txt | xz -d | tar x     # src, tb, prog, steps
bash bundle7b.txt > /dev/null              # fpga, fpga_de2, ext, ext_bne, scripts
bash de2lint.txt                           # DE2 top levels + lint.sh
cd lab && chmod -R u+w .                   # the code pack files are read-only (lab12_faults.sh copies them)
bash edap7.sh 13                           # or 1..12, bne; with Verilator: bash lint.sh
```

| Script | Purpose |
|---|---|
| `edap7.sh N` | `./run_lab.sh N`, the VCD signals of the exercise printed as a table (`vcdsel.py`), then the experiment of the Procedure (mutants in `src/ext/mut/`) |
| `edap7.sh bne` | Lab 12, Exercise 3: unit test `tb_bne` and the regression of 10 programs with `mipsgold.py --ext` |
| `lab12_ext.sh` | Lab 12, Exercises 1–2: fault injection with `t5_mine` added and fault F10 |
| `lint.sh` | `verilator --lint-only -Wall` on `top_de10lite`, `top_basys3`, `top_de2`, `top_de2_lab` |
| `vcdsel.py` | prints selected signals of a VCD file at every change |
| `render_waveforms.py` | draws the waveform PNGs of `evidence/` from the tables in `../logs/exNN.log` |

`../run_lab.sh` rebuilds exactly the same `lab/` tree from this repository (checked with `diff -r` against the tree unpacked from the three files above) and runs `edap7.sh` there.
