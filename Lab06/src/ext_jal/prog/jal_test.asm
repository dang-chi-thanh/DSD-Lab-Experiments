# jal_test.asm - Lab Exercise 12: directed test of the new instruction jal
#   checks: R[31] = PC + 4 (two different jal), the jump target (forward), no fall-through,
#           R[31] used as a source operand, old instructions (addi, beq, j, sw) still work
#   end: writes 7 to address 84 -> the done LED of the FPGA board (like the Lab 11 program)
main:   addi $2, $0, 0        # 0x00  $2 = 0 (loop counter)
loop:   jal  body             # 0x04  $31 = 0x08, PC = body
        addi $5, $0, 9        # 0x08  skipped: jal must not fall through
body:   addi $2, $2, 1        # 0x0c  $2 = $2 + 1
        addi $6, $0, 2        # 0x10  $6 = 2
        beq  $2, $6, out      # 0x14  2nd pass: leave the loop
        j    loop             # 0x18  1st pass: jal again
out:    sw   $31, 80($0)      # 0x1c  mem[80] = 0x08 (return address of the jal at 0x04)
        addi $7, $31, -1      # 0x20  $7 = 8 - 1 = 7
        jal  end              # 0x24  $31 = 0x28, PC = end
        addi $7, $0, 0        # 0x28  skipped
end:    sw   $7, 84($0)       # 0x2c  mem[84] = 7 -> done
halt:   j    halt             # 0x30  stop here (the FPGA keeps running)
