# t3_branch.s - directed test of branches and jumps (flush)
        addi x1, x0, 0          # x1 = sum = 0
        addi x2, x0, 5          # x2 = i = 5
loop:   add  x1, x1, x2         # sum = sum + i
        addi x2, x2, -1         # i = i - 1
        beq  x2, x0, out        # taken when i = 0; compare operand forwarded from Memory
        jal  x0, loop           # backward jump (link register x0: nothing written)
out:    sw   x1, 0(x0)          # [0] = 15
        lw   x4, 0(x0)          # x4 = 15
        beq  x4, x1, skip       # stall (load-use) and then taken
        addi x5, x0, -1         # flushed
        addi x5, x0, -1         # flushed
skip:   addi x5, x0, 3          # x5 = 3
        beq  x5, x0, bad        # not taken
        jal  x6, fwd            # forward jump, x6 = address of the next instruction
        addi x5, x0, 99         # flushed
fwd:    beq  x0, x0, last       # taken branch at a jump target
bad:    addi x5, x0, 77         # never executed
last:   sw   x5, 4(x0)          # [4] = 3
        sw   x6, 8(x0)          # [8] = 0x38
done:   beq  x0, x0, done
