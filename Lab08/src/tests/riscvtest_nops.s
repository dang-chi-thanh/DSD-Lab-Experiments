# riscvtest_nops.s - riscvtest.s made hazard-free by software (for step 6: no hazard unit)
#   rule 1: a result can be read 3 instructions later (2 nops in between), because the
#           register file is written in the first half and read in the second half of a cycle
#   rule 2: the 2 instructions after a TAKEN branch or jump are always executed -> nops
#   expected result: [96] = 7, [100] = 25 (as riscvtest.s)
main:   addi x2, x0, 5          # x2 = 5
        addi x3, x0, 12         # x3 = 12
        nop
        nop
        addi x7, x3, -9         # x7 = 3          (x3 written 3 instructions earlier)
        nop
        nop
        or   x4, x7, x2         # x4 = 7
        nop
        nop
        and  x5, x3, x4         # x5 = 4
        nop
        nop
        add  x5, x5, x4         # x5 = 11
        nop
        nop
        beq  x5, x7, end        # not taken
        slt  x4, x3, x4         # x4 = 0
        nop
        nop
        beq  x4, x0, around     # taken
        nop                     # executed: no flush in step 6
        nop                     # executed: no flush in step 6
        addi x5, x0, 0          # skipped
around: slt  x4, x7, x2         # x4 = 1
        nop
        nop
        add  x7, x4, x5         # x7 = 12
        nop
        nop
        sub  x7, x7, x2         # x7 = 7
        nop
        nop
        sw   x7, 84(x3)         # [96] = 7
        lw   x2, 96(x0)         # x2 = 7
        nop
        nop
        add  x9, x2, x5         # x9 = 18
        jal  x3, end            # x3 = return address
        nop                     # executed: no flush in step 6
        nop                     # executed: no flush in step 6
        addi x2, x0, 1          # skipped
end:    add  x2, x2, x9         # x2 = 25
        nop
        nop
        sw   x2, 0x20(x3)       # [x3 + 32] = 25
done:   beq  x2, x2, done       # infinite loop
