    ORG 0x8000

    LD A, 0x47           ; bright white on black
    LD (0x5C8D), A
    XOR A
    CALL 0x229B          ; ROM: black border
    CALL 0x0DAF          ; ROM: clear the screen

loop:
    HALT
    CALL position
    CALL erase_sprite
    CALL read_input      ; A = what is held
    CALL steer
    CALL animate
    CALL position
    LD A, (shown)
    CALL draw_masked
    JR loop

; move, and choose the frame: tilted, or level with its flame
steer:
    LD (held), A
    LD A, (frame)        ; 0 or 1, the level ship
    LD (shown), A
    LD A, (held)
    BIT 0, A             ; left
    JR Z, try_right
    LD A, (ship_x)
    CP 2
    RET C
    SUB 2
    LD (ship_x), A
    LD A, 2              ; the left tilt
    LD (shown), A
    RET
try_right:
    BIT 1, A             ; right
    RET Z
    LD A, (ship_x)
    CP 232
    RET NC
    ADD A, 2
    LD (ship_x), A
    LD A, 3              ; the right tilt
    LD (shown), A
    RET

position:
    LD A, (ship_x)
    LD C, A
    LD B, 150
    RET

ship_x:     DEFB 116
held:       DEFB 0
shown:      DEFB 0
frame:      DEFB 0
anim_timer: DEFB 6

; count down, and swap frames when the count reaches zero
animate:
    LD HL, anim_timer
    DEC (HL)
    RET NZ
    LD (HL), 6           ; frames to wait
    LD A, (frame)
    XOR 1
    LD (frame), A
    RET

    INCLUDE "input.asm"
    INCLUDE "masked.asm"
    INCLUDE "screen.asm"
    INCLUDE "fighter_sprite.asm"

    END 0x8000
