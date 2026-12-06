# test_ext.asm - Experiment 6: tests ori (ZERO-extended immediate) and bne
        ori  $t0, $zero, 0x8001  # $t0 = 0x00008001 (sign extension would give 0xffff8001!)
        ori  $t1, $t0, 0x00f0    # $t1 = 0x000080f1
        addi $t2, $zero, 5       # counter = 5
        addi $t3, $zero, 0       # sum = 0
loop:   add  $t3, $t3, $t2       # sum = sum + counter
        addi $t2, $t2, -1        # counter = counter - 1
        bne  $t2, $zero, loop    # repeat while counter != 0 (taken 4 times)
        sw   $t3, 84($zero)      # mem[84] = 5 + 4 + 3 + 2 + 1 = 15
        sw   $t1, 88($zero)      # mem[88] = 0x80f1
end:    j    end
