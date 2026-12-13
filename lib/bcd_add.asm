    ORG 0x8000

    CALL debug_init

    ; --- 089995 + 001238 as three-byte decimal numbers (BCD) ---
    LD HL, price         ; first number
    LD DE, extra         ; second number
    LD B, 3              ; three bytes = six decimal digits
    CALL bcd_add         ; price = price + extra

    ; Print the answer, most significant byte first
    LD A, (price + 2)
    CALL print_bcd
    LD A, (price + 1)
    CALL print_bcd
    LD A, (price)
    CALL print_bcd       ; Shows 091233
    LD A, 13
    RST 0x10

    RET

; Add two BCD numbers, least significant byte first.
; Input:  HL = first number (also receives the answer), DE = second number,
;         B = number of bytes
; Changes: A, B, DE, HL, flags (carry = 1 if the answer did not fit)
bcd_add:
    OR A                 ; clear the carry before the first byte
bcd_add_byte:
    LD A, (DE)
    ADC A, (HL)          ; add the two bytes plus the carry from the byte below
    DAA                  ; turn the binary sum back into two decimal digits
    LD (HL), A
    INC DE               ; INC does not touch the carry flag,
    INC HL               ; so the carry survives to the next byte
    DJNZ bcd_add_byte    ; and so does DJNZ
    RET

; Print one BCD byte as its two decimal digits
print_bcd:
    PUSH AF
    RRCA
    RRCA
    RRCA
    RRCA                 ; swap the two halves of the byte
    CALL print_digit     ; the tens digit
    POP AF
                         ; Fall through: print_digit prints the units
print_digit:
    AND %00001111        ; keep the lower four bits: one digit, 0-9
    ADD A, '0'           ; turn it into the character
    RST 0x10
    RET

; BCD: one decimal digit per hex digit, so 0x95 holds "95". Lowest pair first
price:  DB 0x95, 0x99, 0x08    ; 089995
extra:  DB 0x38, 0x12, 0x00    ; 001238

    INCLUDE "debug_output.asm"
    END 0x8000
