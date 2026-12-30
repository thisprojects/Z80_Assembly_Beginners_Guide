; Explosions, from Chapter 30. Needs objects.asm, masked.asm, screen128.asm, alien.asm and boom_sprite.asm
; an object with +0 = 2 is exploding, and +7 counts its frames down
BOOM_TIME EQU 12          ; 3 pictures, 4 frames each

; in: A = picture (0-2), B = y, C = x    changes A, B, DE, HL
draw_boom:
    ADD A, A
    ADD A, A
    ADD A, A
    ADD A, A             ; each picture has a table of 16 bytes
    LD E, A
    LD A, C
    AND 7
    ADD A, A
    ADD A, E
    LD E, A
    LD D, 0
    LD HL, boom_frame0_shifts
    ADD HL, DE
    LD E, (HL)
    INC HL
    LD D, (HL)
    CALL scr_addr
    LD B, 16
    JP masked_row

; count an explosion down, and free the object at the end    in: IX
tick_boom:
    LD A, (IX+0)
    CP 2
    RET NZ
    DEC (IX+7)
    RET NZ
    LD (IX+0), 0
    RET

; draw the object at IX as an alien or as an explosion
show_alien_or_boom:
    LD A, (IX+0)
    OR A
    RET Z
    CP 1
    JP Z, show_alien
    LD C, (IX+1)
    LD B, (IX+2)
    CALL remember
    LD A, BOOM_TIME
    SUB (IX+7)           ; frames since it blew up
    RRA
    RRA
    AND 3                ; a new picture every 4
    JP draw_boom
