    ORG 0x8000

    CALL new_game
main:
    CALL play_frame
    LD A, (lives)
    OR A
    JR NZ, main
    CALL draw_panel      ; bring every number up to date
    LD BC, 11 * 256 + 7
    LD HL, game_over_words
    CALL draw_text
    CALL flip
done:
    JR done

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
