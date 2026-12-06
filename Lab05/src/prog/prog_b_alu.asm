# prog_b_alu.asm - Experiment 3, step B: addi and the R-type instructions only (no memory, no branch)
        addi $t0, $zero, 32      # $t0 = 32 = 0x20
        addi $t1, $zero, 55      # $t1 = 55 = 0x37
        and  $s0, $t0, $t1       # $s0 = 0x20 & 0x37 = 0x20
        or   $s1, $t0, $t1       # $s1 = 0x20 | 0x37 = 0x37
        add  $s2, $t0, $t1       # $s2 = 32 + 55 = 87
        sub  $s3, $t0, $t1       # $s3 = 32 - 55 = -23 = 0xffffffe9
        slt  $s4, $s3, $s2       # $s4 = (-23 < 87) = 1   (signed compare)
        slt  $s5, $s2, $s3       # $s5 = (87 < -23) = 0
        addi $s6, $s3, -9        # $s6 = -23 - 9 = -32 = 0xffffffe0
        add  $zero, $t0, $t1     # writes to $0 are ignored: $0 stays 0
        add  $s7, $zero, $t1     # $s7 = 0 + 55 = 55
