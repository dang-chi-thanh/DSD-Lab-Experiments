# myprog.asm - Lab Exercise 10, Exercise 2: sum = 4 + 3 + 2 + 1 with a loop (beq / j)
        addi $2, $0, 0        # sum = 0
        addi $3, $0, 4        # i = 4
loop:   beq  $3, $0, done     # i == 0 -> done
        add  $2, $2, $3       # sum = sum + i
        addi $3, $3, -1       # i = i - 1
        j    loop
done:   sw   $2, 84($0)       # mem[84] = 10
        lw   $4, 84($0)       # $4 = mem[84] = 10
