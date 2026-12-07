    ORG 0x8000

    LD A, 0xA5
    CALL send_byte       ; the speaker line goes low, then 1 0 1 0 0 1 0 1, then high

    RET

; Send one byte down the speaker/EAR line (bit 4 of port 0xFE), least
; significant bit first, framed by a low start bit and a high stop bit.
; Input: A = the byte. Changes: A, B, C, D, flags
; Leaves interrupts enabled.
send_byte:
    DI                   ; an interrupt would stretch whichever bit it landed in
    LD C, A              ; keep the byte safe in C
    XOR A
    OUT (0xFE), A        ; start bit: line low
    CALL bit_time
    LD B, 8              ; eight data bits
send_bit:
    LD A, C
    AND 1                ; the lowest bit of the byte: 0 or 1
    RLCA
    RLCA
    RLCA
    RLCA                 ; move it to bit 4, the speaker bit
    OUT (0xFE), A
    CALL bit_time
    SRL C                ; bring the next bit down to bit 0
    DJNZ send_bit
    LD A, %00010000
    OUT (0xFE), A        ; stop bit: line high again
    CALL bit_time
    EI
    RET

; Hold the line for one bit time. A bigger D means a slower bit rate.
bit_time:
    LD D, 100
bit_wait:
    DEC D
    JR NZ, bit_wait
    RET

    END 0x8000
