# t2_lwstall.s - directed test of the load-use stall
        addi x1, x0, 40         # x1 = 40 (base address)
        addi x2, x0, 7          # x2 = 7
        sw   x2, 0(x1)          # [40] = 7
        addi x3, x0, 9          # x3 = 9
        sw   x3, 4(x1)          # [44] = 9
        sw   x1, 12(x1)         # [52] = 40
        lw   x4, 0(x1)          # x4 = 7
        add  x5, x4, x2         # x5 = 14   STALL: load result used as rs1
        lw   x6, 4(x1)          # x6 = 9
        sub  x7, x2, x6         # x7 = -2   STALL: load result used as rs2
        lw   x8, 0(x1)          # x8 = 7
        sw   x8, 8(x1)          # [48] = 7  STALL: loaded value is stored at once
        lw   x9, 8(x1)          # x9 = 7
        nop                     #           one instruction in between: no stall
        add  x10, x9, x9        # x10 = 14  forwarded from Writeback
        lw   x11, 12(x1)        # x11 = 40
        lw   x12, 4(x11)        # x12 = 9   STALL: loaded value is a base address
        lw   x0, 0(x1)          # load to x0 (discarded)
        add  x13, x0, x2        # x13 = 7   stall caused by Rs1D = RdE = 0 (harmless)
        sw   x12, 16(x1)        # [56] = 9
        sw   x5, 20(x1)         # [60] = 14
done:   beq  x0, x0, done
