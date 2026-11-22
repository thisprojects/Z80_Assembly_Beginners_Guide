    ORG 0x8000

    CALL debug_init

    ; --- LDIR: copy a string ---
    LD HL, label_copy
    CALL print_string
    LD HL, source        ; Copy from here...
    LD DE, dest          ; ...to here
    LD BC, 6             ; Six bytes: "ABCDE" and its terminator
    LDIR                 ; Repeat until BC reaches 0
    LD HL, dest
    CALL print_string    ; Should display: ABCDE
    LD A, 13
    RST 0x10

    ; --- CPIR: find a byte ---
    LD HL, label_find
    CALL print_string
    LD HL, text          ; Where to search
    LD BC, text_len      ; How many bytes to search
    LD A, 'W'            ; The byte to find
    CPIR                 ; Compare A with (HL), step HL forward, repeat
    JR NZ, not_found     ; Z clear: we ran out of bytes without a match
    DEC HL               ; HL now points at the 'W'
    CALL print_string    ; Should display: World
    JR find_done
not_found:
    LD A, '?'
    RST 0x10
find_done:
    LD A, 13
    RST 0x10

    ; --- CPIR with no match ---
    LD HL, label_miss
    CALL print_string
    LD HL, text
    LD BC, text_len
    LD A, 'z'
    CPIR
    JR Z, miss_found
    LD A, '?'            ; Should display: ?
    RST 0x10
miss_found:
    LD A, 13
    RST 0x10

    ; --- LDDR: shift an array up one place without overwriting it ---
    LD HL, buf + 4       ; Last byte of the source
    LD DE, buf + 5       ; Last byte of the destination (one place higher)
    LD BC, 5             ; Five bytes
    LDDR                 ; Copy backwards, so nothing is overwritten early

    LD HL, label_shift
    CALL print_string
    LD HL, buf
    LD B, 6
shift_loop:
    LD A, (HL)
    PUSH HL
    PUSH BC
    CALL print_number
    LD A, 32
    RST 0x10
    POP BC
    POP HL
    INC HL
    DJNZ shift_loop      ; Should display: 1 1 2 3 4 5
    LD A, 13
    RST 0x10

    RET

source: DB "ABCDE", 0
dest:   DS 6
text:   DB "Hello World"
text_len EQU $ - text
        DB 0             ; Terminator, so print_string stops
buf:    DB 1, 2, 3, 4, 5, 0

label_copy:  DB "copy:  ", 0
label_find:  DB "find:  ", 0
label_miss:  DB "miss:  ", 0
label_shift: DB "shift: ", 0

    INCLUDE "debug_output.asm"
    END 0x8000
