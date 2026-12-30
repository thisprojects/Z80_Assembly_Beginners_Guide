; One life after another, from Chapter 33.
; Needs panel.asm, player.asm and alien.asm
SAFETIME  EQU 100        ; frames of safety after losing a life
NEARBY    EQU 10         ; how close is a crash

; a fresh start: screens, panel, score, lives and positions
new_game:
    CALL double_init
    LD HL, score
    LD B, 6
zero:
    LD (HL), '0'
    INC HL
    DJNZ zero
    LD A, 3
    LD (lives), A
    XOR A
    LD (safe), A
    LD (which), A
    LD IX, ship
    CALL forget
    LD (IX+1), 116
    LD (IX+2), 160
    LD IX, alien
    CALL forget
    LD (IX+1), 116
    LD (IX+2), 0
    CALL draw_panel
    CALL flip
    JP draw_panel

; the object at IX is not drawn on either screen
forget:
    LD (IX+4), 255
    LD (IX+6), 255
    RET

; one frame of the game
play_frame:
    CALL erase_ship
    LD IX, alien
    CALL erase_alien
    CALL read_input
    LD (held), A
    CALL move_ship
    CALL clamp_ship
    CALL fall
    CALL crash
    LD IX, alien
    CALL show_alien
    LD A, (safe)
    AND 4                ; while safe, four frames off and four on
    CALL Z, draw_ship
    CALL update_panel
    HALT
    JP flip

; the alien falls. One that gets past scores 100, and the next starts
fall:
    LD HL, alien+2
    INC (HL)
    INC (HL)
    LD A, (HL)
    CP 178
    RET C
    LD (HL), 0
    LD HL, score + 3     ; the hundreds digit
    LD B, 1
    CALL add_digit
    LD HL, which
    LD A, (HL)
    INC A
    AND 3
    LD (HL), A
    LD E, A
    LD D, 0
    LD HL, columns
    ADD HL, DE
    LD A, (HL)
    LD (alien+1), A
    RET

; touching? Lose a life, then be safe for a while
crash:
    LD HL, safe
    LD A, (HL)
    OR A
    JR Z, can_be_hit
    DEC (HL)
    RET
can_be_hit:
    LD A, (ship+1)
    LD HL, alien+1
    SUB (HL)
    ADD A, NEARBY-1
    CP 2*NEARBY-1
    RET NC
    LD A, (ship+2)
    INC HL
    SUB (HL)
    ADD A, NEARBY-1
    CP 2*NEARBY-1
    RET NC
    LD HL, lives
    DEC (HL)
    LD A, SAFETIME
    LD (safe), A
    RET

; add B (0 to 9) to the digit at HL, as in g33_score_digits
add_digit:
    LD A, (HL)
    ADD A, B
    CP '9' + 1
    JR C, store
    SUB 10
    LD (HL), A
    DEC HL
    LD B, 1
    JR add_digit
store:
    LD (HL), A
    RET

safe:    DEFB 0
which:   DEFB 0          ; which column comes next
columns: DEFB 116, 40, 150, 80
alien:   DEFB 1, 116, 0, 0, 255, 0, 255, 0

game_over_words: DEFM "GAME OVER"
                 DEFB 0
