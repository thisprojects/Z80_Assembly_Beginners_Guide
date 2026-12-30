; A red square crossing row 12, from Chapter 32: something that must not stop for the music
move_square:             ; call once a frame
    LD HL, ticks
    INC (HL)
    LD A, (HL)
    AND 3
    RET NZ               ; it moves every 4th frame
    LD HL, (square)
    LD (HL), 0x38        ; white again
    INC L
    LD A, L
    CP 0xA0              ; past column 31?
    JR NZ, on_row
    LD L, 0x80
on_row:
    LD (HL), 0x10        ; red
    LD (square), HL
    RET

ticks:  DEFB 0
square: DEFW 0x5980      ; colour of row 12, column 0
