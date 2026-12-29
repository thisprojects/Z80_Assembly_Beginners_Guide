    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

loop:
    HALT
    CALL position
    CALL erase_sprite
    CALL move_ship       ; moves every frame
    CALL animate         ; changes picture every sixth
    CALL position
    LD A, (frame)
    CALL draw_masked
    JR loop

; bounce ship_x between 0 and 232
move_ship:
    LD A, (ship_x)
    LD HL, dx
    ADD A, (HL)
    LD (ship_x), A
    OR A
    JR Z, turn
    CP 232
    RET NZ
turn:
    LD A, (HL)
    NEG
    LD (HL), A
    RET

; out: B = y, C = x    changes A
position:
    LD A, (ship_x)
    LD C, A
    LD B, 120
    RET

ship_x: DEFB 20
dx:     DEFB 1

; count down, and swap frames when the count reaches zero
animate:
    LD HL, anim_timer
    DEC (HL)
    RET NZ
    LD (HL), 6           ; frames to wait
    LD A, (frame)
    XOR 1
    LD (frame), A
    RET

frame:      DEFB 0
anim_timer: DEFB 6

    INCLUDE "masked.asm"
    INCLUDE "screen.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
