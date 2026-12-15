#!/bin/sh
# asm.sh prog.s out.hex : assemble an RV32I program (riscv binutils not available -> rvasm.py)
python3 "$(dirname "$0")/rvasm.py" "$1" "$2"
