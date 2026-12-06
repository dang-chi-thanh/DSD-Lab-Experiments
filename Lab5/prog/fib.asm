# fib.asm - Experiment 5 demo: the first 16 Fibonacci numbers -> data memory words 0 .. 15
#   watch them appear on the HEX displays: mem[0] = 0, mem[4] = 1, mem[8] = 1, mem[12] = 2 ...
        addi $t0, $zero, 0       # F(n)   = 0
        addi $t1, $zero, 1       # F(n+1) = 1
        addi $t3, $zero, 0       # address = 0
        addi $t4, $zero, 64      # end address = 16 words x 4 bytes
loop:   beq  $t3, $t4, done      # 16 numbers stored?
        sw   $t0, 0($t3)         # mem[address] = F(n)
        add  $t2, $t0, $t1       # F(n+2) = F(n) + F(n+1)
        add  $t0, $t1, $zero     # shift: F(n)   <- F(n+1)
        add  $t1, $t2, $zero     #        F(n+1) <- F(n+2)
        addi $t3, $t3, 4         # next word
        j    loop
done:   add  $s0, $t0, $zero     # $s0 = F(16) = 987 = 0x3db
end:    j    end
