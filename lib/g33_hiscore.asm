    ORG 0x8000

    CALL double_init
start:
    CALL title_screen
    CALL new_game
    CALL draw_best
    CALL flip
    CALL draw_best
play:
    CALL play_frame
    LD A, (lives)
    OR A
    JR NZ, play
    CALL check_best
    CALL game_over_screen
    JP start

game_over_screen:
    CALL draw_panel      ; bring every number up to date
    LD BC, 11 * 256 + 7
    LD HL, game_over_words
    CALL draw_text
    CALL flip
    LD B, 150            ; three seconds
linger:
    HALT
    DJNZ linger
    RET

; is this score the best so far? Compare digit by digit, from the left
check_best:
    LD HL, score
    LD DE, best
    LD B, 6
compare:
    LD A, (DE)
    CP (HL)
    JR C, new_best       ; best < score
    RET NZ               ; best > score
    INC HL
    INC DE
    DJNZ compare
    RET
new_best:
    LD HL, score
    LD DE, best
    LD BC, 6
    LDIR
    RET

; on the hidden screen, under the lives
draw_best:
    LD BC, 9 * 256 + PANEL + 1
    LD HL, word_best
    CALL draw_text
    LD BC, 10 * 256 + PANEL + 1
    LD HL, best
    JP draw_text

word_best: DEFM "BEST"
           DEFB 0
best:      DEFM "000000"
           DEFB 0

    INCLUDE "title.asm"
    INCLUDE "game.asm"
    INCLUDE "panel.asm"
    INCLUDE "font.asm"
    INCLUDE "player.asm"
    INCLUDE "alien.asm"
    INCLUDE "objects.asm"
    INCLUDE "input.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen128.asm"
    INCLUDE "fighter_sprite.asm"
    INCLUDE "alien_sprite.asm"

    END 0x8000
