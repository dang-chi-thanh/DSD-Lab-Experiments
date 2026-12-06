# prog_c_mem.asm - Experiment 3, step C: adds lw and sw (Lab 5 sample 1, offsets made word-aligned)
        addi $s0, $zero, 33      # $s0 = 33
        addi $s1, $zero, 66      # $s1 = 66
        add  $s2, $s0, $s1       # $s2 = 99
        sub  $s3, $s1, $s0       # $s3 = 33
        sw   $s3, 1($s2)         # mem[99 + 1 = 100] = 33
        lw   $s1, 1($s2)         # $s1 = mem[100] = 33
        sw   $s2, 104($zero)     # mem[104] = 99
        lw   $s4, 104($zero)     # $s4 = 99
        add  $s5, $s4, $s1       # $s5 = 99 + 33 = 132
        addi $t0, $zero, 112     # $t0 = 112
        sw   $s5, -4($t0)        # negative offset: mem[112 - 4 = 108] = 132
