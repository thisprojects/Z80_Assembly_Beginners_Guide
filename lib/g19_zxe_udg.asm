    ORG 0x8000

    LD A, (ship_sprite_attr_data)   ; the colour chosen in the editor
    LD (0x5C8D), A
    CALL 0x0DAF            ; ROM: clear the screen
    LD A, 2
    CALL 0x1601            ; ROM: print to the upper screen

    LD HL, ship_sprite_udg_data     ; the picture drawn in the editor
    LD (0x5C7B), HL
    LD HL, message
next:
    LD A, (HL)
    OR A
    RET Z
    RST 0x10
    INC HL
    JR next

message:
    DEFB 22, 10, 15, 144, 145       ; AT 10,15 and the top half
    DEFB 22, 11, 15, 146, 147       ; AT 11,15 and the bottom half
    DEFB 0

    INCLUDE "ship_data.asm"

    END 0x8000
