; Enemies from a level table, from Chapter 34. Needs objects.asm and alien.asm, and from your
; program: ALIENS, aliens, level, FORMATION, FIRSTSPEED and TOPSPEED
SPACING EQU 32           ; pixels between the ships of a formation

; go to the top of the level
start_waves:
    LD HL, level
    LD (wave_at), HL
    LD A, (HL)
    LD (wave_wait), A
    LD A, FIRSTSPEED
    LD (speed), A
    RET

; once a frame: count down, then bring on the next entry
wave_tick:
    LD HL, wave_wait
    DEC (HL)
    RET NZ
    LD HL, (wave_at)
    INC HL               ; past the delay
    LD A, (HL)           ; type of enemy
    INC HL
    LD C, (HL)           ; where across
    INC HL
    PUSH HL
    OR A
    JR Z, placed         ; type 0 is only a pause
    BIT 7, A             ; bit 7: a whole formation
    JR NZ, formation
    CALL add_enemy
    JR placed
formation:
    AND 0x7F
    LD B, FORMATION
one_of:
    PUSH AF
    CALL add_enemy
    LD A, C
    ADD A, SPACING
    LD C, A
    POP AF
    DJNZ one_of
placed:
    POP HL
    LD A, (HL)           ; the next delay
    OR A
    JR NZ, more
    CALL harder          ; 0: the level is over. Start it again
    LD HL, level
    LD A, (HL)
more:
    LD (wave_wait), A
    LD (wave_at), HL
    RET

harder:
    LD HL, speed
    LD A, (HL)
    CP TOPSPEED
    RET NC
    INC (HL)
    RET

; an enemy of type A at x = C, if a place is free. Keeps BC
add_enemy:
    PUSH BC
    LD L, A
    LD IX, aliens
    LD B, ALIENS
    LD DE, OBJECT
find_place:
    LD A, (IX+0)
    OR A
    JR Z, place_it
    ADD IX, DE
    DJNZ find_place
    POP BC
    RET
place_it:
    LD (IX+0), 1
    LD (IX+1), C
    LD (IX+2), 0
    LD (IX+7), L         ; its type
    POP BC
    RET

; move every living enemy. Type 1 comes straight down, type 2 weaves
move_enemies:
    LD IX, aliens
    LD B, ALIENS
move_one:
    LD A, (IX+0)
    CP 1
    JR NZ, moved_one
    LD A, (IX+2)
    LD HL, speed
    ADD A, (HL)
    CP 177
    JR C, still_on
    LD (IX+0), 0         ; gone off the bottom
    JR moved_one
still_on:
    LD (IX+2), A
    LD A, (IX+7)
    CP 2
    JR NZ, moved_one
    BIT 5, (IX+2)        ; 32 lines one way, 32 the other
    JR NZ, weave_left
    INC (IX+1)
    JR moved_one
weave_left:
    DEC (IX+1)
moved_one:
    LD DE, OBJECT
    ADD IX, DE
    DJNZ move_one
    RET

erase_enemies:
    LD IX, aliens
    LD B, ALIENS
erase_one:
    PUSH BC
    CALL erase_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ erase_one
    RET

show_enemies:
    LD IX, aliens
    LD B, ALIENS
show_one:
    PUSH BC
    CALL show_alien
    LD DE, OBJECT
    ADD IX, DE
    POP BC
    DJNZ show_one
    RET

wave_at:   DEFW 0        ; the next entry
wave_wait: DEFB 0        ; frames until it comes
speed:     DEFB 1        ; lines a frame
