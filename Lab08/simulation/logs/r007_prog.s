addi x1, x0, -9
addi x2, x0, -31
addi x3, x0, 0
addi x4, x0, 33
addi x5, x0, -44
addi x6, x0, -41
sw x5, 0(x0)
sw x1, 4(x0)
sw x3, 8(x0)
sw x5, 12(x0)
sw x1, 16(x0)
sw x5, 20(x0)
sw x2, 24(x0)
sw x1, 28(x0)
add x4, x1, x2
andi x1, x5, -49
addi x4, x1, -30
slt x2, x5, x1
slt x6, x2, x1
addi x2, x3, -49
lw x4, 24(x0)
sw x4, 20(x0)
add x2, x6, x2
slti x5, x4, 9
lw x1, 24(x0)
or x3, x2, x4
slt x6, x1, x5
sw x6, 20(x0)
addi x5, x4, 5
ori x6, x1, 50
add x4, x6, x3
beq x2, x5, L0
L0:
andi x2, x3, 37
or x4, x1, x2
ori x3, x2, 42
jal x2, L1
addi x1, x0, 111
L1:
add x2, x6, x2
ori x5, x2, -63
slt x5, x3, x5
slt x2, x6, x5
lw x6, 24(x0)
or x4, x1, x4
sub x1, x2, x4
add x5, x1, x1
addi x5, x1, -46
beq x4, x2, L2
addi x3, x3, 2
addi x4, x1, -6
L2:
sw x4, 16(x0)
and x1, x6, x3
addi x6, x2, -12
sw x1, 32(x0)
sw x2, 36(x0)
sw x3, 40(x0)
sw x4, 44(x0)
sw x5, 48(x0)
sw x6, 52(x0)
done: beq x0, x0, done
