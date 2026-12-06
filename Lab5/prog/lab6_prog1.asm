# lab6_prog1.asm - Testing Assembly Program 1 of the old Lab 6 (needs bne: Experiment 6)
#   change: the offset 0x02 is now 0x03 so that the address 0x55 + 3 = 0x58 is word-aligned
Begin:  addi $s2, $zero, 0x55    # $s2 = 0x55
        addi $s3, $zero, 0x22    # $s3 = 0x22
        addi $s5, $zero, 0x77    # $s5 = 0x77
        add  $s4, $s2, $s3       # $s4 = 0x77
        sub  $s1, $s2, $s3       # $s1 = 0x33
        sw   $s1, 0x03($s2)      # mem[0x58] = 0x33
        lw   $s6, 0x03($s2)      # $s6 = mem[0x58] = 0x33
        bne  $s5, $s4, End       # 0x77 == 0x77: NOT taken
        addi $s8, $zero, 0x10    # executed: $s8 = 0x10
        beq  $s5, $s4, End       # taken
        addi $s8, $zero, 0x20    # skipped
End:    j    End                 # stop
