# sum10.asm - Lab Exercise 11, step 5: my own program, sum = 1 + 2 + ... + 10 = 55
        addi $1, $0, 0        # $1 = sum
        addi $2, $0, 1        # $2 = i
        addi $3, $0, 11       # $3 = limit
loop:   add  $1, $1, $2       # sum = sum + i      (i forwarded from Memory)
        addi $2, $2, 1        # i = i + 1
        beq  $2, $3, fin      # i == 11 ? (branch stall: i comes from the instruction just before)
        j    loop
fin:    sw   $1, 80($0)       # Mem[80] = 55
        lw   $4, 80($0)       # $4 = 55
done:   j    done
