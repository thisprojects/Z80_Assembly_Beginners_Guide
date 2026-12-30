    ORG 0x8000

    CALL double_init
start:
    CALL title_screen
    CALL new_game
main:
    LD A, (ship)
    OR A
    JP Z, game_over      ; the last ship has finished exploding
    CALL erase_ship      ; rub everything out, on the hidden screen
    CALL erase_shots
    CALL erase_enemies
    CALL erase_stars

    CALL move_stars      ; move everything
    CALL player
    CALL clamp_ship
    CALL move_shots
    CALL wave_tick
    LD HL, half          ; the enemies move on every other frame only
    LD A, (HL)
    XOR 1
    LD (HL), A
    CALL NZ, move_enemies
    CALL burn            ; count down the explosions
    CALL check_hits      ; see what hit what
    LD A, (safe)
    OR A
    CALL Z, check_ship
    CALL new_booms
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
    CALL update_panel
    HALT
    CALL flip
    JR main

game_over:
    CALL music_init      ; silence
    CALL check_best
    CALL draw_panel      ; bring every number up to date
    CALL draw_best
    LD BC, 11 * 256 + 7
    LD HL, over_words
    CALL draw_text
    CALL flip
    LD B, 150            ; three seconds
linger:
    HALT
    DJNZ linger
    JP start

; put everything back as it was before the first game
new_game:
    CALL double_init
    LD HL, score
    LD B, 6
zero:
    LD (HL), '0'
    INC HL
    DJNZ zero
    LD A, START_LIVES
    LD (lives), A
    XOR A
    LD (safe), A
    LD (cooldown), A
    LD (sfx_time), A
    LD (sfx_kind), A
    LD IX, ship
    LD B, 1
    CALL empty
    LD IX, shots
    LD B, BULLETS
    CALL empty
    LD IX, aliens
    LD B, ALIENS
    CALL empty
    CALL new_ship
    CALL scatter
    CALL confine_stars
    CALL start_waves
    CALL draw_panel      ; on one screen
    CALL draw_best
    CALL flip
    CALL draw_panel      ; and on the other
    CALL draw_best
    JP music_init

; B objects from IX: not in use, and not drawn on either screen
empty:
    LD (IX+0), 0
    LD (IX+4), 255
    LD (IX+6), 255
    LD DE, OBJECT
    ADD IX, DE
    DJNZ empty
    RET

; a ship, where the first one starts
new_ship:
    LD HL, ship
    LD (HL), 1
    INC HL
    LD (HL), 84
    INC HL
    LD (HL), 160
    RET

; keep the stars out of the panel
confine_stars:
    LD IX, stars
    LD B, STARS
    LD DE, STARSIZE
confine:
    LD A, (IX+1)
    CP 192
    JR C, inside
    SUB 64
    LD (IX+1), A
inside:
    ADD IX, DE
    DJNZ confine
    RET

; steer and fire, or count down the ship's explosion
player:
    LD HL, safe
    LD A, (HL)
    OR A
    JR Z, not_safe
    DEC (HL)
not_safe:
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
    LD A, (lives)
    OR A
    JR Z, no_more
    LD A, SAFETIME
    LD (safe), A
    JP new_ship
no_more:
    LD (ship), A         ; A = 0: the game is over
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

burn:
    LD IX, aliens
    LD B, ALIENS
burn_one:
    LD A, (IX+0)
    CP 2
    CALL Z, tick_boom
    LD DE, OBJECT
    ADD IX, DE
    DJNZ burn_one
    RET

; whatever blew up in this frame still has a full timer: sound, score and lives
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
    LD HL, score + 4     ; the tens digit
    LD B, POINTS
    CALL add_digit
    POP BC
no_boom:
    LD DE, OBJECT
    ADD IX, DE
    DJNZ each_boom
    LD A, (ship)
    CP 2
    RET NZ
    LD A, (ship+7)
    CP BOOM_TIME
    RET NZ
    LD HL, lives
    DEC (HL)
    RET

show_ship:
    LD A, (ship)
    OR A
    RET Z
    CP 2
    JR Z, ship_boom
    LD A, (safe)
    AND 4                ; while safe, four frames off and four on
    RET NZ
    JP draw_ship
ship_boom:
    LD IX, ship
    JP show_alien_or_boom

; add B (0 to 9) to the digit at HL, carrying to the left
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

check_best:
    LD HL, score
    LD DE, best
    LD B, 6
compare:
    LD A, (DE)
    CP (HL)
    JR C, new_best
    RET NZ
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

draw_best:
    LD BC, 9 * 256 + PANEL + 1
    LD HL, word_best
    CALL draw_text
    LD BC, 10 * 256 + PANEL + 1
    LD HL, best
    JP draw_text

cooldown:   DEFB 0
half:       DEFB 0
safe:       DEFB 0
word_best:  DEFM "BEST"
            DEFB 0
best:       DEFM "000000"
            DEFB 0
over_words: DEFM "GAME OVER"
            DEFB 0

    INCLUDE "tuning.asm"
    INCLUDE "waves.asm"
    INCLUDE "level.asm"
    INCLUDE "title_bank.asm"
    INCLUDE "panel.asm"
    INCLUDE "font.asm"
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

    DEFS 0xC000 - $      ; the picture goes in RAM bank 0, out of the code's way
    INCBIN "title.scr"

    END 0x8000
