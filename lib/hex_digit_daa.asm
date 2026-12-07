    ORG 0x8000

    CALL debug_init

    ; Turn each value 0-15 into its hex digit without a single jump
    LD B, 16
    LD C, 0              ; C = the value being converted
next_digit:
    LD A, C
    ADD A, 0x90
    DAA
    ADC A, 0x40
    DAA
    RST 0x10             ; Print the digit
    INC C
    DJNZ next_digit
    LD A, 13
    RST 0x10             ; Shows 0123456789ABCDEF

    RET

    INCLUDE "debug_output.asm"
    END 0x8000
