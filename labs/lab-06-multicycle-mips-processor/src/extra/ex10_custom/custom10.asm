# custom10.asm - Lab Exercise 10 custom 8-instruction program (Student: Chu Nguyen Phuoc Loc, <STUDENT_ID>)
        addi $2, $0, 10       # $2 = 10
        addi $3, $0, 4        # $3 = 4
        sub  $4, $2, $3       # $4 = 6
        add  $5, $4, $3       # $5 = 10
        beq  $2, $5, store    # taken (10 == 10) -> skip next
        addi $4, $0, 99       # skipped
store:  sw   $4, 80($0)       # Mem[80] = 6
        lw   $6, 80($0)       # $6 = 6
        addi $6, $6, 1        # $6 = 7
        sw   $6, 84($0)       # Mem[84] = 7 (done!)
