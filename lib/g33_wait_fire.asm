    ORG 0x8000

    XOR A
    OUT (254), A
    LD HL, title_scr
    LD DE, 0x4000
    LD BC, 6912
    LDIR
release:                 ; first, wait until fire is NOT held
    CALL read_input
    BIT 4, A
    JR NZ, release
press:                   ; then wait for a new press
    CALL read_input
    BIT 4, A
    JR Z, press
    CALL 0x0DAF          ; clear the screen
done:
    JR done

title_scr:
    INCBIN "title.scr"

    INCLUDE "input.asm"

    END 0x8000
