; Debug helpers for looking at bytes in hexadecimal.
; Prints with RST 0x10: open the screen first (CALL debug_init).
;
;   print_hex  - print A as two hex digits, e.g. 255 prints FF.  Input: A
;                Changes: A, flags
;   dump       - print B bytes of memory as hex, separated by spaces.
;                Input: HL = first address, B = number of bytes
;                (B = 0 prints 256 bytes). Changes: A, B, HL, flags

; --- Print A as two hex digits ---
print_hex:
    PUSH AF
    SRL A
    SRL A
    SRL A
    SRL A                ; A = the upper four bits
    CALL print_nibble
    POP AF               ; The original byte again
                         ; Fall through: print_nibble keeps only the lower four bits

; --- Print the lower four bits of A as one hex digit (0-9, A-F) ---
print_nibble:
    AND %00001111
    ADD A, '0'           ; 0-9 become '0'-'9'
    CP '9' + 1
    JR C, nibble_out     ; Still a digit: print it
    ADD A, 'A' - '9' - 1 ; 10-15: skip the gap between '9' and 'A'
nibble_out:
    RST 0x10
    RET

; --- Print B bytes starting at HL, as hex, with a space after each ---
dump:
    LD A, (HL)
    CALL print_hex
    LD A, ' '
    RST 0x10
    INC HL
    DJNZ dump
    RET
