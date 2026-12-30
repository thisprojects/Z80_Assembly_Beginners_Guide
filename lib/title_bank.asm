; The title screen, from Chapter 34, with the picture kept in RAM bank 0 at 0xC000.
; Needs screen128.asm and input.asm. Your program must put title.scr at 0xC000
title_scr EQU 0xC000

title_screen:
    XOR A
    OUT (254), A
    LD A, (screen_base)
    RLA
    CALL C, flip         ; make the screen at 0x4000 the hidden one
    XOR A
    CALL set_bank        ; bank 0, where the picture is
    LD HL, title_scr
    LD DE, 0x4000
    LD BC, 6912
    LDIR
    LD A, 7
    CALL set_bank        ; bank 7 again, the other screen
    CALL flip
release:
    CALL read_input
    BIT 4, A
    JR NZ, release
press:
    HALT
    CALL read_input
    BIT 4, A
    JR Z, press
    RET
