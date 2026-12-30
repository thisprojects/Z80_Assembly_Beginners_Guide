; A table of bullets, from Chapter 29. Needs bullet.asm
BULLETS EQU 6

; fly up, and switch off at the top    in: IX
move_shot:
    LD A, (IX+0)
    OR A
    RET Z
    LD A, (IX+2)
    SUB 4
    JR C, shot_gone
    LD (IX+2), A
    RET
shot_gone:
    LD (IX+0), 0
    RET

; do the same to every bullet in the table
erase_shots:
    LD IX, shots
    LD B, BULLETS
erase_next:
    PUSH BC
    CALL erase_shot
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ erase_next
    RET

move_shots:
    LD IX, shots
    LD B, BULLETS
    LD DE, OBJECT
move_next:
    CALL move_shot
    ADD IX, DE
    DJNZ move_next
    RET

show_shots:
    LD IX, shots
    LD B, BULLETS
show_next:
    PUSH BC
    CALL show_shot
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ show_next
    RET

shots:
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
    DEFB 0, 0, 0, 0, 255, 0, 255, 0
