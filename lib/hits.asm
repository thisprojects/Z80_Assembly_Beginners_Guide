; The aliens of comet_03, and what hits what, from Chapter 30.
; Needs objects.asm, shots.asm and boom.asm
ALIENS EQU 3             ; a fourth would not fit in one frame
HITBOX    EQU 10             ; the size of the ship's and an alien's box

; every bullet against every alien
check_hits:
    LD IX, shots
    LD B, BULLETS
each_shot:
    LD A, (IX+0)
    OR A
    JR Z, next_shot
    LD A, (IX+1)
    ADD A, 4
    LD E, A              ; the middle of the bullet, across
    LD A, (IX+2)
    ADD A, 4
    LD D, A              ; and down
    LD HL, aliens
    LD C, ALIENS
each_alien:
    LD A, (HL)
    CP 1                 ; only a living alien can be hit
    JR NZ, next_alien
    PUSH HL
    INC HL
    LD A, E
    SUB (HL)
    CP 16
    JR NC, missed
    INC HL
    LD A, D
    SUB (HL)
    CP 16
    JR NC, missed
    POP HL
    LD (HL), 2           ; the alien is exploding
    PUSH DE
    LD DE, 7
    ADD HL, DE
    LD (HL), BOOM_TIME   ; for this many frames
    POP DE
    LD (IX+0), 0         ; the bullet is used up
    JR next_shot
missed:
    POP HL
next_alien:
    PUSH DE
    LD DE, OBJECT
    ADD HL, DE
    POP DE
    DEC C
    JR NZ, each_alien
next_shot:
    PUSH DE
    LD DE, OBJECT
    ADD IX, DE
    POP DE
    DJNZ each_shot
    RET

; every alien against the ship: both blow up
check_ship:
    LD A, (ship)
    CP 1
    RET NZ               ; the ship is already exploding
    LD IX, aliens
    LD B, ALIENS
each_foe:
    LD A, (IX+0)
    CP 1
    JR NZ, next_foe
    LD A, (ship+1)
    SUB (IX+1)
    ADD A, HITBOX-1
    CP 2*HITBOX-1
    JR NC, next_foe
    LD A, (ship+2)
    SUB (IX+2)
    ADD A, HITBOX-1
    CP 2*HITBOX-1
    JR NC, next_foe
    LD (IX+0), 2
    LD (IX+7), BOOM_TIME
    LD HL, ship
    LD (HL), 2
    LD A, BOOM_TIME
    LD (ship+7), A
    RET
next_foe:
    LD DE, OBJECT
    ADD IX, DE
    DJNZ each_foe
    RET

aliens:
    DEFB 1, 30, 0, 0, 255, 0, 255, 0
    DEFB 1, 110, 90, 0, 255, 0, 255, 0
    DEFB 1, 190, 40, 0, 255, 0, 255, 0
