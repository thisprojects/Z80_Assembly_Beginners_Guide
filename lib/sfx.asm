; The game's two sound effects, from Chapter 32. Both borrow one channel from the music
CHANNEL EQU 2            ; C, where the drums are

sfx_laser:
    LD A, (sfx_kind)
    CP 2
    RET Z                ; do not cut an explosion short
    LD A, 1
    LD (sfx_kind), A
    LD A, 12             ; frames
    LD (sfx_time), A
    LD E, 1              ; tone
    JR borrow

sfx_boom:
    LD A, 2
    LD (sfx_kind), A
    LD A, 30
    LD (sfx_time), A
    LD E, 2              ; noise
borrow:
    PUSH DE
    LD A, CHANNEL
    CALL music_lend
    POP DE
    LD A, CHANNEL
    JP music_sfx_mixer

; call once a frame, after music_tick
sfx_tick:
    LD A, (sfx_time)
    OR A
    RET Z
    DEC A
    LD (sfx_time), A
    JR Z, sfx_over
    LD E, A              ; E = time left
    LD A, (sfx_kind)
    DEC A
    JR NZ, boom_step
    LD A, 8 + CHANNEL    ; laser: volume = time left
    CALL music_ay_write
    LD A, E
    ADD A, A
    ADD A, A
    ADD A, A
    ADD A, A
    CPL                  ; the pitch falls
    LD E, A
    LD A, 2 * CHANNEL
    CALL music_ay_write
    LD A, 2 * CHANNEL + 1
    LD E, 0
    JP music_ay_write
boom_step:
    SRL E                ; volume = half the time left
    LD A, 8 + CHANNEL
    CALL music_ay_write
    LD A, (sfx_time)
    CPL
    AND 31               ; the noise gets deeper
    LD E, A
    LD A, 6
    JP music_ay_write
sfx_over:
    LD (sfx_kind), A     ; A = 0
    LD A, CHANNEL
    JP music_return

sfx_time: DEFB 0         ; frames left
sfx_kind: DEFB 0         ; 0 none, 1 laser, 2 explosion
