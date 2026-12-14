# t6_bne.asm - Lab Exercise 12, Exercise 3: test of the new instruction bne (assemble with --ext)
        addi $1, $0, 5
        addi $2, $0, 5
        addi $3, $0, 7
        bne  $1, $2, bad1     # 5 != 5 ? no -> not taken
        addi $4, $0, 1        # executed: $4 = 1
        bne  $1, $3, skip1    # 5 != 7 -> taken
        addi $4, $0, 99       # flushed
skip1:  addi $5, $3, -2       # $5 = 5
        bne  $5, $1, bad2     # $5 from the instruction just before: branch stall + ForwardAD; equal -> not taken
        sw   $5, 40($0)       # Mem[40] = 5
        lw   $6, 40($0)       # $6 = 5
        bne  $6, $3, skip2    # operand from a load just before: 2 stall cycles; 5 != 7 -> taken
        addi $4, $0, 98       # flushed
skip2:  addi $7, $0, 3        # loop counter
loop:   addi $7, $7, -1
        bne  $7, $0, loop     # taken twice, not taken once
        sw   $4, 44($0)       # Mem[44] = 1
done:   j    done
bad1:   addi $8, $0, 1
        j    done
bad2:   addi $8, $0, 2
        j    done
