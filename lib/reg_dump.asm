    ORG 0x8000

    CALL debug_init

    LD A, 0x12
    LD BC, 0x3456
    LD DE, 0x789A
    LD HL, 0xBCDE
    CALL dump_regs       ; Shows 12 3456 789A BCDE

    ; dump_regs keeps these registers, so a second call prints the same line
    CALL dump_regs       ; Shows 12 3456 789A BCDE

    RET

; Print A, BC, DE and HL in hex on one line. Keeps all the main registers,
; the flags and IX. Like any printing, it changes some shadow registers.
dump_regs:
    PUSH AF
    PUSH BC
    PUSH DE
    PUSH HL
    PUSH IX
    LD IX, 0
    ADD IX, SP           ; IX now points at the saved copies on the stack
    LD A, (IX+9)         ; A as it was (the stack holds IX, HL, DE, BC, AF,
    CALL print_hex       ; newest first, each pair low byte first)
    LD A, ' '
    RST 0x10
    LD A, (IX+7)         ; B
    CALL print_hex
    LD A, (IX+6)         ; C
    CALL print_hex
    LD A, ' '
    RST 0x10
    LD A, (IX+5)         ; D
    CALL print_hex
    LD A, (IX+4)         ; E
    CALL print_hex
    LD A, ' '
    RST 0x10
    LD A, (IX+3)         ; H
    CALL print_hex
    LD A, (IX+2)         ; L
    CALL print_hex
    LD A, 13
    RST 0x10
    POP IX
    POP HL
    POP DE
    POP BC
    POP AF
    RET

    INCLUDE "debug_output.asm"
    INCLUDE "debug_hex.asm"
    END 0x8000
