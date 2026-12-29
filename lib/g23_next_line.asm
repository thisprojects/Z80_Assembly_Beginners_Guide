    ORG 0x8000

    CALL 0x0DAF
    LD HL, 0x400F        ; top line, column 15
    LD B, 192            ; every line of the screen
down:
    LD (HL), 0x18
    CALL next_line
    DJNZ down
forever:
    JR forever

; move HL down one pixel line    changes A
next_line:
    INC H
    LD A, H
    AND 7
    RET NZ               ; still in the same character square
    LD A, L
    ADD A, 32            ; the next character row
    LD L, A
    RET C                ; we are now in the next third
    LD A, H
    SUB 8                ; same third: undo the carry into H
    LD H, A
    RET

    END 0x8000
