STARS EQU 20
RECORD EQU 5              ; bytes for each star: y, x, speed, old y on each screen

    ORG 0x8000

    CALL double_init
    CALL scatter
main:
    CALL erase_ship      ; rub out, on the hidden screen
    CALL erase_stars
    CALL move_stars
    CALL steer
    CALL animate
    CALL draw_stars      ; stars first, so the ship is on top
    CALL draw_ship
    HALT
    CALL flip
    JR main

; ---- the ship ----------------------------------------------------------
; out: HL = where this screen's old ship x, y is kept    changes A
ship_place:
    LD HL, old_ship
    LD A, (screen_base)
    RLA                  ; carry set for 0xC0
    RET NC
    INC HL
    INC HL
    RET

erase_ship:
    CALL ship_place
    LD C, (HL)
    INC HL
    LD B, (HL)
    JP erase_sprite

draw_ship:
    CALL ship_place
    LD A, (ship_x)
    LD (HL), A
    LD C, A
    INC HL
    LD A, (ship_y)
    LD (HL), A
    LD B, A
    LD A, (shown)
    JP draw_masked

; move the ship, and choose its frame: tilted, or level with its flame
steer:
    CALL read_input      ; A = what is held
    LD (held), A
    LD A, (frame)        ; 0 or 1, the level ship
    LD (shown), A

    LD HL, ship_x
    LD A, (held)
    BIT 0, A             ; left
    JR Z, not_west
    LD A, (HL)
    OR A
    JR Z, not_west
    SUB 2
    LD (HL), A
    LD A, 2              ; the left tilt
    LD (shown), A
not_west:
    LD A, (held)
    BIT 1, A             ; right
    JR Z, not_east
    LD A, (HL)
    CP 232
    JR Z, not_east
    ADD A, 2
    LD (HL), A
    LD A, 3              ; the right tilt
    LD (shown), A
not_east:
    LD HL, ship_y
    LD A, (held)
    BIT 2, A             ; up
    JR Z, not_north
    LD A, (HL)
    OR A
    JR Z, not_north
    SUB 2
    LD (HL), A
not_north:
    LD A, (held)
    BIT 3, A             ; down
    RET Z
    LD A, (HL)
    CP 176
    RET Z
    ADD A, 2
    LD (HL), A
    RET

; count down, and swap flame frames when the count reaches zero
animate:
    LD HL, anim_timer
    DEC (HL)
    RET NZ
    LD (HL), 6
    LD A, (frame)
    XOR 1
    LD (frame), A
    RET

; ---- the stars ---------------------------------------------------------
erase_stars:
    LD IX, stars
    LD B, STARS
erase_star:
    PUSH BC
    LD B, (IX+3)         ; old y on the screen at 0x4000
    LD A, (screen_base)
    RLA
    JR NC, erase_byte
    LD B, (IX+4)         ; old y on the screen at 0xC000
erase_byte:
    LD C, (IX+1)
    CALL scr_addr
    LD (HL), 0           ; safe: nothing is drawn until all is erased
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ erase_star
    RET

move_stars:
    LD IX, stars
    LD B, STARS
    LD DE, RECORD
move_star:
    LD A, (IX+0)
    ADD A, (IX+2)        ; speed 1 or 2
    CP 192
    JR C, moved
    SUB 192
moved:
    LD (IX+0), A
    ADD IX, DE
    DJNZ move_star
    RET

draw_stars:
    LD IX, stars
    LD B, STARS
draw_star:
    PUSH BC
    LD B, (IX+0)
    LD C, (IX+1)
    CALL plot
    LD A, (screen_base)
    RLA
    LD A, (IX+0)         ; remember y for this screen
    JR C, drew_hidden
    LD (IX+3), A
    JR drew_one
drew_hidden:
    LD (IX+4), A
drew_one:
    LD DE, RECORD
    ADD IX, DE
    POP BC
    DJNZ draw_star
    RET

; give every star a random place and a speed
scatter:
    LD IX, stars
    LD B, STARS
scatter_one:
    PUSH BC
    CALL random
    LD (IX+1), A         ; x
    CALL random          ; throw one away: neighbours are too alike
    CALL random
    CP 192
    JR C, keep
    SUB 64               ; y has to be on the screen
keep:
    LD (IX+0), A         ; y
    LD (IX+3), A         ; nothing drawn yet on either screen
    LD (IX+4), A
    POP BC
    LD A, B
    AND 1
    INC A                ; every other star is twice as fast
    LD (IX+2), A
    LD DE, RECORD
    ADD IX, DE
    DJNZ scatter_one
    RET

ship_x:     DEFB 116
ship_y:     DEFB 150
old_ship:   DEFB 116, 150, 116, 150
held:       DEFB 0
shown:      DEFB 0
frame:      DEFB 0
anim_timer: DEFB 6
stars:      DEFS STARS * RECORD

    INCLUDE "input.asm"
    INCLUDE "random.asm"
    INCLUDE "plot.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
