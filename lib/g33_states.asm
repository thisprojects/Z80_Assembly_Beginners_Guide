    ORG 0x8000

    CALL double_init
start:
    CALL title_screen
    CALL new_game
play:
    CALL play_frame
    LD A, (lives)
    OR A
    JR NZ, play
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
