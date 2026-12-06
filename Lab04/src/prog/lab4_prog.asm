# lab4_prog.asm - the test program of the old Lab 4 (instruction memory), corrected
#   used in Lab 4 only as the CONTENT of the instruction memory (Experiments 4 and 5);
#   Lab 8 executes programs like this one.
        addi $t0, $zero, 32     # $t0 = 32
        addi $t1, $zero, 55     # $t1 = 55
        and  $s0, $t0, $t1      # $s0 = 32 & 55 = 32
        or   $s0, $t0, $t1      # $s0 = 32 | 55 = 55
        sw   $s0, 4($zero)      # mem[4] = 55
        sw   $t0, 8($zero)      # mem[8] = 32
        add  $s1, $t0, $t1      # $s1 = 87
        sub  $s2, $t0, $t1      # $s2 = -23
        beq  $s1, $s2, error0   # not taken
        lw   $s1, 4($zero)      # $s1 = 55
        andi $s2, $s1, 0x48     # $s2 = 55 & 0x48 = 0  (old comment said 48: the code is 0x48)
        beq  $s1, $s2, error1   # not taken
        lw   $s3, 8($zero)      # $s3 = 32
        beq  $s0, $s3, error2   # not taken (55 != 32)
last:   slt  $s4, $s2, $s1      # $s4 = (0 < 55) = 1
        beq  $s4, $zero, exit   # not taken the first time
        add  $s2, $s1, $zero    # $s2 = 55
        j    last               # back to slt: now 55 < 55 = 0 -> exit
error0: addi $t0, $zero, 0
        addi $t1, $zero, 0
        j    exit
error1: addi $t0, $zero, 1
        addi $t1, $zero, 1
        j    exit
error2: addi $t0, $zero, 2
        addi $t1, $zero, 2
        j    exit
error3: addi $t0, $zero, 3
        addi $t1, $zero, 3
        j    exit
        nop
exit:   j    exit               # address 0x7C = word 31, as in the old program
