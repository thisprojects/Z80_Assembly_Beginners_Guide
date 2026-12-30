; Things that remember where they are on each screen, from Chapter 29. Needs screen128.asm
; An object is 8 bytes, pointed at by IX:
;   +0 in use?   +1 x   +2 y
;   +3, +4  x, y drawn on the screen at 0x4000
;   +5, +6  x, y drawn on the screen at 0xC000
;   +7 spare
; a drawn y of 255 means that nothing is there
OBJECT EQU 8

; out: B = y, C = x of what the hidden screen holds, and forget it
;      Z set if it holds nothing    changes A
take_old:
    LD A, (screen_base)
    RLA                  ; carry set for 0xC0
    JR C, take_other
    LD C, (IX+3)
    LD B, (IX+4)
    LD (IX+4), 255
    JR taken
take_other:
    LD C, (IX+5)
    LD B, (IX+6)
    LD (IX+6), 255
taken:
    LD A, B
    INC A                ; 255 + 1 = 0
    RET

; in: B = y, C = x, about to be drawn on the hidden screen    changes A
remember:
    LD A, (screen_base)
    RLA
    JR C, remember_other
    LD (IX+3), C
    LD (IX+4), B
    RET
remember_other:
    LD (IX+5), C
    LD (IX+6), B
    RET
