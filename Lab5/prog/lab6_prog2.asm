# lab6_prog2.asm - Testing Assembly Program 2 of the old Lab 6 (needs bne: Experiment 6)
#   change: the offset 0x02 is now 0x03 so that the address 0x55 + 3 = 0x58 is word-aligned
Begin:  addi $s2, $zero, 0x55    # $s2 = 0x55
        addi $s3, $zero, 0x22    # $s3 = 0x22
        addi $s5, $zero, 0x77    # $s5 = 0x77
        add  $s4, $s2, $s3       # $s4 = 0x77
        sub  $s1, $s2, $s3       # $s1 = 0x33
        sw   $s1, 0x03($s2)      # mem[0x58] = 0x33
        lw   $s6, 0x03($s2)      # $s6 = mem[0x58] = 0x33
        beq  $s5, $s4, End       # 0x77 == 0x77: taken
        addi $s8, $zero, 0x10    # skipped
        bne  $s5, $s4, End       # skipped
        addi $s8, $zero, 0x20    # skipped  -> $s8 stays 0
End:    j    End                 # stop
