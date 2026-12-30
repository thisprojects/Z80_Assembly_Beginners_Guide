FIRE_DELAY EQU 10

    ORG 0x8000

    CALL double_init
    CALL scatter
    CALL music_init
main:
    CALL erase_ship      ; rub everything out, on the hidden screen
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
    CALL erase_stars

    CALL move_stars      ; move everything
    CALL player
    CALL move_shots
    LD IX, aliens
    LD B, ALIENS
update:
    PUSH BC
    CALL update_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ update
    CALL check_hits      ; see what hit what
    CALL check_ship
    CALL new_booms       ; anything just blown up?
    CALL music_tick
    CALL sfx_tick

    CALL draw_stars      ; draw everything, the ship last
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
    CALL show_ship
    HALT
    CALL flip
    JR main

; an alien whose explosion timer is still full was hit in this frame
new_booms:
    LD IX, aliens
    LD B, ALIENS
each_boom:
    LD A, (IX+0)
    CP 2
    JR NZ, no_boom
    LD A, (IX+7)
    CP BOOM_TIME
    JR NZ, no_boom
    PUSH BC
    CALL sfx_boom
    POP BC
no_boom:
    LD DE, OBJECT
    ADD IX, DE
    DJNZ each_boom
    RET

; steer and fire, or count down the ship's explosion
player:
    LD HL, cooldown
    LD A, (HL)
    OR A
    JR Z, cooled
    DEC (HL)
cooled:
    LD A, (ship)
    CP 2
    JR Z, blown_up
    CALL read_input
    LD (held), A
    CALL move_ship
    LD A, (held)
    BIT 4, A
    CALL NZ, fire
    RET
blown_up:
    LD HL, ship+7
    DEC (HL)
    RET NZ
    LD HL, ship          ; a new ship, where the first one started
    LD (HL), 1
    INC HL
    LD (HL), 116
    INC HL
    LD (HL), 160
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
    JP sfx_laser

; move one alien. A dead one comes back at the top    in: IX
update_alien:
    LD A, (IX+0)
    OR A
    JR Z, new_alien
    CP 2
    JP Z, tick_boom
    INC (IX+2)
    LD A, (IX+2)
    CP 177
    RET C
new_alien:
    CALL random
    CP 232
    JR C, place
    SUB 100              ; keep it on the screen
place:
    LD (IX+1), A
    LD (IX+2), 0
    LD (IX+0), 1
    RET

show_ship:
    LD A, (ship)
    CP 1
    JP Z, draw_ship
    LD IX, ship
    JP show_alien_or_boom

cooldown: DEFB 0

    INCLUDE "player.asm"
    INCLUDE "shots.asm"
    INCLUDE "bullet.asm"
    INCLUDE "hits.asm"
    INCLUDE "boom.asm"
    INCLUDE "stars.asm"
    INCLUDE "input.asm"
    INCLUDE "random.asm"
    INCLUDE "plot.asm"
    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked_fast.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"
    INCLUDE "bullet_sprite.asm"
    INCLUDE "boom_sprite.asm"
    INCLUDE "sfx.asm"
    INCLUDE "beat_lib.asm"

    END 0x8000
