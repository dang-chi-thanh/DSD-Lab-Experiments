# t5_mine.asm - Lab Exercise 12, Exercise 1: a test that detects F2 and F5 (not t1, not t2)
        addi $1, $0, 7        # $1 = 7
        addi $2, $0, 84       # $2 = 84 (address)
        sw   $1, 0($2)        # Mem[84] = 7
        add  $0, $1, $1       # writes $0 (no effect): RegWriteM = 1, WriteRegM = 0 in the next cycle
        sub  $3, $1, $0       # rtE = 0: must read 0, $3 = 7   (F2 forwards 14 -> $3 = -7)
        lw   $4, 0($2)        # $4 = 7
        addi $5, $0, 1        # independent instruction
        beq  $4, $1, ok       # load two instructions earlier: must stall once (F5: compares a stale $4)
        addi $6, $0, 99       # must be flushed
ok:     sw   $3, 4($2)        # Mem[88] = 7
done:   j    done
