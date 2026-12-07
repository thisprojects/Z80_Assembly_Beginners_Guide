    ORG 0x8000

    CALL debug_init

    LD A, (0x5C78)       ; the ROM's frame counter: the low byte of FRAMES
    LD C, A              ; remember where it started

    LD A, 10
    CALL wait_frames     ; pause for ten frames (a fifth of a second)

    LD A, (0x5C78)
    SUB C                ; frames that went by
    CALL print_number    ; Shows 10
    LD A, 13
    RST 0x10

    RET

; Wait for A frames (A/50 of a second). Needs interrupts enabled.
; Input: A = number of frames (not 0). Changes: A, B, flags
wait_frames:
    LD B, A
wait_one:
    HALT                 ; sleep until the next 50 Hz interrupt
    DJNZ wait_one
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
