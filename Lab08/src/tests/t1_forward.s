# t1_forward.s - directed test of the forwarding paths (no loads, no taken branches)
        addi x1, x0, 10         # x1 = 10
        addi x2, x1, 5          # x2 = 15   SrcA from Memory          (ForwardAE = 10)
        add  x3, x1, x2         # x3 = 25   SrcA from W, SrcB from M  (FAE = 01, FBE = 10)
        sub  x4, x3, x1         # x4 = 15   SrcA from M, x1 from the register file
        addi x1, x0, 1          # x1 = 1
        addi x1, x1, 2          # x1 = 3    SrcA from M
        add  x5, x1, x1         # x5 = 6    x1 in M (3) and in W (1): Memory must win
        or   x6, x5, x4         # x6 = 15   SrcA from M
        addi x0, x6, 1          # writes x0: the result must be discarded
        add  x7, x0, x6         # x7 = 15   x0 must NOT be forwarded; x6 from W
        sw   x7, 0(x0)          # [0] = 15  store data from M          (FBE = 10)
        andi x8, x7, 12         # x8 = 12   SrcA from W
        sw   x5, 4(x8)          # [16] = 6  base address from M
        slt  x9, x8, x7         # x9 = 1    SrcA from W
        sw   x9, 8(x0)          # [8] = 1   store data from M
done:   beq  x0, x0, done
