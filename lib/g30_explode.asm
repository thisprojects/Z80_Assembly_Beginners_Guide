ALIENS     EQU 5
FIRE_DELAY EQU 10

    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship
    CALL erase_shots
    LD IX, aliens
    LD B, ALIENS
rub_out:
    PUSH BC
    CALL erase_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ rub_out
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL move_shots
    CALL cool
    LD A, (held)
    BIT 4, A             ; fire
    CALL NZ, fire
    LD IX, aliens
    LD B, ALIENS
update:
    PUSH BC
    CALL update_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ update
    CALL check_hits
    CALL show_shots
    LD IX, aliens
    LD B, ALIENS
show:
    PUSH BC
    CALL show_alien_or_boom
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ show
    CALL draw_ship
    HALT
    CALL flip
    JR main

cool:
    LD HL, cooldown
    LD A, (HL)
    OR A
    RET Z
    DEC (HL)
    RET

fire:
    LD A, (cooldown)
    OR A
    RET NZ
    LD IX, shots
    LD B, BULLETS
    LD DE, OBJECT
look:
    LD A, (IX+0)
    OR A
    JR Z, free
    ADD IX, DE
    DJNZ look
    RET
free:
    LD A, FIRE_DELAY
    LD (cooldown), A
    LD (IX+0), 1
    LD A, (ship+1)
    ADD A, 4
    LD (IX+1), A
    LD A, (ship+2)
    SUB 8
    LD (IX+2), A
    RET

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

update_alien:
    CALL drift
    JP tick_boom         ; count down, if it is exploding

; one line down, and back to the top    in: IX
drift:
    LD A, (IX+0)
    CP 1
    RET NZ               ; dead ones do not move
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    RET C
    LD (IX+2), 0
    RET

cooldown: DEFB 0
aliens:
    DEFB 1, 24, 0, 0, 255, 0, 255, 0
    DEFB 1, 72, 70, 0, 255, 0, 255, 0
    DEFB 1, 120, 30, 0, 255, 0, 255, 0
    DEFB 1, 168, 100, 0, 255, 0, 255, 0
    DEFB 1, 216, 50, 0, 255, 0, 255, 0

    INCLUDE "player.asm"
    INCLUDE "shots.asm"
    INCLUDE "bullet.asm"
    INCLUDE "input.asm"
    INCLUDE "boom.asm"
    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"
    INCLUDE "bullet_sprite.asm"
    INCLUDE "boom_sprite.asm"

    END 0x8000
