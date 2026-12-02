# bne_test.asm - Lab Exercise 12 directed test for bne (backward loop, taken & not taken)
        addi $2, $0, 3        # $2 = loop counter = 3
        addi $3, $0, 0        # $3 = accumulator = 0
loop:   add  $3, $3, $2       # $3 += $2  (3 -> 5 -> 6)
        addi $2, $2, -1       # $2 -= 1   (2 -> 1 -> 0)
        bne  $2, $0, loop     # backward branch: taken twice, not taken when $2 == 0
        bne  $3, $0, ok       # forward branch: taken (6 != 0)
        addi $3, $0, 99       # skipped poison instruction
ok:     addi $3, $3, 1        # $3 = 6 + 1 = 7
        sw   $3, 84($0)       # Mem[84] = 7 (verified!)
halt:   j    halt
