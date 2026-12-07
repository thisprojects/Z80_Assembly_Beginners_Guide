    ORG 0x8000

    CALL debug_init

    ; --- Build the vector table: 257 bytes, all 0x91, at 0x9000 ---
    ; Whatever byte the hardware supplies on the bus, the CPU reads a
    ; vector of 0x9191 from the table
    LD HL, 0x9000
    LD DE, 0x9001
    LD BC, 256
    LD (HL), 0x91
    LDIR                 ; copies each byte to the next one, filling 257 bytes

    ; --- Put a JP to our handler at the address 0x9191 ---
    LD A, 0xC3           ; the opcode for JP
    LD (0x9191), A
    LD HL, tick_handler
    LD (0x9192), HL

    DI
    LD A, 0x90           ; the table starts at 0x9000: its high byte goes in I
    LD I, A
    IM 2
    EI

    LD B, 5
wait_five:
    HALT                 ; each interrupt runs tick_handler, then HALT ends
    DJNZ wait_five

    DI
    IM 1                 ; hand the interrupt back to the ROM
    EI

    LD A, (ticks)
    CALL print_number    ; Shows 5
    LD A, 13
    RST 0x10

    RET

; Runs fifty times a second. It must leave every register as it found it.
tick_handler:
    PUSH AF
    LD A, (ticks)
    INC A
    LD (ticks), A
    POP AF
    EI                   ; interrupts are off after an interrupt: turn them back on
    RETI                 ; return from interrupt

ticks:  DB 0

    INCLUDE "debug_output.asm"
    END 0x8000
