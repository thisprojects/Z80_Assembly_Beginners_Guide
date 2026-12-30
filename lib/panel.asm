; The panel to the right of the play area, from Chapter 33.
; Needs font.asm, screen128.asm and player.asm
PANEL     EQU 24         ; the play area is columns 0 to 23
SHIPEDGE  EQU 174        ; as far right as the ship may go

; draw the whole panel on the hidden screen
draw_panel:
    LD A, (screen_base)
    OR 0x18              ; the colours of the same screen
    LD H, A
    LD L, PANEL
    LD B, 24
tint_row:
    LD C, 8
tint:
    LD (HL), 0x46        ; bright yellow
    INC HL
    DEC C
    JR NZ, tint
    LD DE, 24
    ADD HL, DE
    DJNZ tint_row
    LD BC, 24 * 256 + PANEL
edge_down:
    DEC B
    LD A, '|'
    CALL draw_char       ; row B, column 24
    LD A, B
    OR A
    JR NZ, edge_down
    LD BC, 1 * 256 + PANEL + 1
    LD HL, word_score
    CALL draw_text
    LD BC, 5 * 256 + PANEL + 1
    LD HL, word_lives
    CALL draw_text
    LD E, 7
all_values:
    PUSH DE
    CALL update_panel
    POP DE
    DEC E
    JR NZ, all_values
    RET

; redraw ONE number: the six score digits and the lives take turns, one a frame.
; Seven is odd, so each lands on one screen and then on the other.
update_panel:
    LD HL, turn
    LD A, (HL)
    INC A
    CP 7
    JR C, turn_ok
    XOR A
turn_ok:
    LD (HL), A
    CP 6
    JR Z, lives_turn
    LD E, A
    LD D, 0
    LD HL, score
    ADD HL, DE
    ADD A, PANEL + 1
    LD C, A
    LD B, 2
    LD A, (HL)
    JP draw_char
lives_turn:
    LD A, (lives)
    ADD A, '0'
    LD BC, 6 * 256 + PANEL + 1
    JP draw_char

; after move_ship: keep the ship out of the panel
clamp_ship:
    LD A, (ship+1)
    CP SHIPEDGE + 1
    RET C
    LD A, SHIPEDGE
    LD (ship+1), A
    RET

word_score: DEFM "SCORE"
            DEFB 0
word_lives: DEFM "LIVES"
            DEFB 0
turn:  DEFB 0
score: DEFM "000000"
lives: DEFB 3
