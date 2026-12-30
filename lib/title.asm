; The title screen, from Chapter 33. Needs screen128.asm, input.asm and title.scr

; show the title picture, and wait for a new press of fire
title_screen:
    XOR A
    OUT (254), A
    LD HL, title_scr
    LD A, (screen_base)
    LD D, A
    LD E, 0              ; the hidden screen
    LD BC, 6912
    LDIR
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

title_scr:
    INCBIN "title.scr"
