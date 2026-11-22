    ORG 0x8000

    CALL debug_init

    LD A, 0
    CALL dispatch        ; Prints: zero
    LD A, 32
    RST 0x10
    LD A, 1
    CALL dispatch        ; Prints: one
    LD A, 32
    RST 0x10
    LD A, 2
    CALL dispatch        ; Prints: two
    LD A, 13
    RST 0x10

    RET

dispatch:
    LD HL, table
    LD E, A
    LD D, 0              ; DE = index
    ADD HL, DE
    ADD HL, DE           ; HL = table + 2 * index
    LD E, (HL)           ; Low byte of the address
    INC HL
    LD D, (HL)           ; High byte of the address
    EX DE, HL            ; HL = the address we read
    JP (HL)              ; Jump to it

table: DW case0, case1, case2   ; A list of 16-bit addresses

case0:
    LD HL, msg0
    JP print_string
case1:
    LD HL, msg1
    JP print_string
case2:
    LD HL, msg2
    JP print_string

msg0: DB "zero", 0
msg1: DB "one", 0
msg2: DB "two", 0

    INCLUDE "debug_output.asm"
    END 0x8000
