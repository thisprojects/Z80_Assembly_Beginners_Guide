    ORG 0x8000

    CALL debug_init

    LD A, %10110101      ; The value to examine
    LD B, 8              ; Eight bits to look at
    LD C, 0              ; C = count of 1 bits
bit_loop:
    SRL A                ; Bit 0 goes into the carry flag
    JR NC, no_bit        ; Carry clear: that bit was 0
    INC C                ; Carry set: that bit was 1
no_bit:
    DJNZ bit_loop
    LD A, C
    CALL print_number    ; Should display 5
    LD A, 13
    RST 0x10

    RET

    INCLUDE "debug_output.asm"
    END 0x8000
