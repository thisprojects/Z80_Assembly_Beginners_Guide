    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen
    LD HL, 0x4000        ; fill the screen with a chequered pattern
background:
    LD A, H
    RRA                  ; carry = odd line?
    LD A, 0xAA
    JR NC, even
    LD A, 0x55
even:
    LD (HL), A
    INC HL
    LD A, H
    CP 0x58
    JR NZ, background

    LD B, 88             ; y
    LD C, 123            ; x
    CALL draw_sprite
    RET

; copy the shifted ship onto the screen.  in: B = y, C = x    changes A, B, DE, HL
draw_sprite:
    CALL scr_addr
    LD DE, ship_frame0_shift3    ; x AND 7 = 3
    LD B, 16
rows:
    LD A, (DE)
    OR (HL)              ; keep what was there too
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    OR (HL)              ; keep what was there too
    LD (HL), A
    INC DE
    INC L
    LD A, (DE)
    OR (HL)              ; keep what was there too
    LD (HL), A
    INC DE
    DEC L
    DEC L
    CALL next_line
    DJNZ rows
    RET

    INCLUDE "screen.asm"
    INCLUDE "ship_sprite.asm"

    END 0x8000
