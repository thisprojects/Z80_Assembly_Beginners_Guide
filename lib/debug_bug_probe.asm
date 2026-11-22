    ORG 0x8000
    CALL debug_init
    LD HL, numbers
    LD B, 5
print_loop:
    LD A, (HL)
    CALL print_number
    LD A, ' '
    RST 0x10
    LD A, H              ; Probe: show HL in hex after the call
    CALL print_hex
    LD A, L
    CALL print_hex
    LD A, 13
    RST 0x10
    INC HL
    DJNZ print_loop
    RET
numbers: DB 1, 2, 3, 4, 5
    INCLUDE "debug_output.asm"
    INCLUDE "debug_hex.asm"
    END 0x8000
