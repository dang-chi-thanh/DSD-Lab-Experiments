# prog_d_branch.asm - Experiment 3, step D: adds beq and j - sum of 1 + 2 + ... + 10
        addi $t0, $zero, 0       # sum = 0
        addi $t1, $zero, 1       # i = 1
        addi $t2, $zero, 11      # limit = 11
loop:   beq  $t1, $t2, done      # if i == 11 leave the loop (taken once, not taken 10 times)
        add  $t0, $t0, $t1       # sum = sum + i
        addi $t1, $t1, 1         # i = i + 1
        j    loop                # back to the test
done:   sw   $t0, 0($zero)       # mem[0] = 55 = 0x37
end:    j    end                 # stop here (the PC stays at end)
