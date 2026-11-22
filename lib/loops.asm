    ORG 0x8000

    CALL debug_init

    ; Part 1: a DJNZ loop adds 10 + 9 + ... + 1
    XOR A                ; A = running total, starting at 0
    LD B, 10             ; B = how many times to go round
sum_loop:
    ADD A, B             ; Add the current value of B to the total
    DJNZ sum_loop        ; Decrement B, and repeat until it reaches 0
    CALL print_number    ; Prints: 55
    LD A, 13
    RST 0x10

    ; Part 2: a while-style loop doubles C while it is below 100
    LD C, 1              ; C = the value to print, starting at 1
double_loop:
    LD A, C
    CP 100               ; Is C 100 or more?
    JR NC, done          ; Yes: stop
    CALL print_number    ; Prints each value (print_number keeps C safe)
    LD A, ' '
    RST 0x10
    SLA C                ; Double C
    JR double_loop       ; Go back and test again
done:
    LD A, 13
    RST 0x10
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
