SHIPS EQU 6               ; up to 12
RECORD EQU 5              ; bytes for each ship: x, dx, y, old x on each screen

    ORG 0x8000

    CALL double_init
main:
    LD A, 2              ; red border: erasing
    OUT (254), A
    CALL erase_all
    CALL move_all
    LD A, 1              ; blue: drawing
    OUT (254), A
    CALL draw_all
    XOR A                ; black: finished
    OUT (254), A
    HALT
    CALL flip
    JR main

; rub out every ship where it was last drawn on the hidden screen
erase_all:
    LD IX, ships
    LD B, SHIPS
erase_next:
    PUSH BC
    LD C, (IX+3)         ; old x on the screen at 0x4000
    LD A, (screen_base)
    RLA
    JR NC, erase_one
    LD C, (IX+4)         ; old x on the screen at 0xC000
erase_one:
    LD B, (IX+2)
    CALL erase_sprite
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ erase_next
    RET

; one step each, turning round at the edges
move_all:
    LD IX, ships
    LD B, SHIPS
    LD DE, RECORD
move_next:
    LD A, (IX+0)
    ADD A, (IX+1)        ; dx is 2, or 254 which is -2
    LD (IX+0), A
    JR Z, turn           ; reached the left edge
    CP 232
    JR NZ, moved
turn:
    LD A, (IX+1)
    NEG
    LD (IX+1), A
moved:
    ADD IX, DE
    DJNZ move_next
    RET

; draw every ship, and remember where on this screen
draw_all:
    LD IX, ships
    LD B, SHIPS
draw_next:
    PUSH BC
    LD C, (IX+0)
    LD B, (IX+2)
    LD A, 0
    CALL draw_masked     ; C is still x afterwards
    LD A, (screen_base)
    RLA
    JR C, drew_hidden
    LD (IX+3), C
    JR drew_one
drew_hidden:
    LD (IX+4), C
drew_one:
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ draw_next
    RET

; x, dx, y, old x (0x4000), old x (0xC000)
ships:
    DEFB 20, 2, 16, 20, 20
    DEFB 180, 254, 64, 180, 180
    DEFB 100, 2, 112, 100, 100
    DEFB 60, 254, 160, 60, 60
    DEFB 140, 2, 0, 140, 140
    DEFB 220, 254, 32, 220, 220
    DEFB 40, 2, 48, 40, 40
    DEFB 200, 254, 80, 200, 200
    DEFB 80, 2, 96, 80, 80
    DEFB 160, 254, 128, 160, 160
    DEFB 120, 2, 144, 120, 120
    DEFB 10, 254, 176, 10, 10

    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
