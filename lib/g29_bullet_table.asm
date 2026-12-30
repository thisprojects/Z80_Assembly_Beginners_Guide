BULLETS EQU 6

    ORG 0x8000

    CALL double_init
main:
    CALL erase_ship      ; rub out, on the hidden screen
    CALL erase_shots
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL move_shots
    LD A, (held)
    BIT 4, A             ; fire
    CALL NZ, fire
    CALL show_shots
    CALL draw_ship
    HALT
    CALL flip
    JR main

; start a bullet in the first free place
fire:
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
    LD (IX+0), 1
    LD A, (ship+1)
    ADD A, 4             ; the middle of the ship
    LD (IX+1), A
    LD A, (ship+2)
    SUB 8                ; just above it
    LD (IX+2), A
    RET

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

    INCLUDE "player.asm"
    INCLUDE "bullet.asm"
    INCLUDE "input.asm"
    INCLUDE "objects.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "bullet_sprite.asm"

    END 0x8000
