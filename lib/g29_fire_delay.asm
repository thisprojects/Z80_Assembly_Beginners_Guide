FIRE_DELAY EQU 10         ; frames between shots

    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship      ; rub out, on the hidden screen
    CALL erase_shots
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL move_shots
    CALL cool
    LD A, (held)
    BIT 4, A             ; fire
    CALL NZ, fire
    CALL show_shots
    CALL draw_ship
    HALT
    CALL flip
    JR main

; count down to zero, and stay there
cool:
    LD HL, cooldown
    LD A, (HL)
    OR A
    RET Z
    DEC (HL)
    RET

; start a bullet in the first free place
fire:
    LD A, (cooldown)
    OR A
    RET NZ               ; too soon after the last one
    LD IX, shots
    LD B, BULLETS
    LD DE, OBJECT
look:
    LD A, (IX+0)
    OR A
    JR Z, free
    ADD IX, DE
    DJNZ look
    RET                  ; all in the air
free:
    LD A, FIRE_DELAY
    LD (cooldown), A
    LD (IX+0), 1
    LD A, (ship+1)
    ADD A, 4             ; the middle of the ship
    LD (IX+1), A
    LD A, (ship+2)
    SUB 8                ; just above it
    LD (IX+2), A
    RET

cooldown: DEFB 0

    INCLUDE "player.asm"
    INCLUDE "shots.asm"
    INCLUDE "bullet.asm"
    INCLUDE "input.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "bullet_sprite.asm"

    END 0x8000
