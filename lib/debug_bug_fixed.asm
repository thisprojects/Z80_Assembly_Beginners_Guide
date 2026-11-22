    ORG 0x8000

    CALL debug_init

    ; Print the five numbers in the table. This is the fixed version.
    LD HL, numbers
    LD B, 5
print_loop:
    LD A, (HL)
    PUSH HL              ; print_number changes HL, so save it
    CALL print_number
    POP HL               ; ...and get it back
    LD A, ' '
    RST 0x10
    INC HL
    DJNZ print_loop
    LD A, 13
    RST 0x10

    RET

numbers: DB 1, 2, 3, 4, 5

    INCLUDE "debug_output.asm"
    END 0x8000
