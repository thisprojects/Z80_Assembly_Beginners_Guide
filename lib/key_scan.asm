    ORG 0x8000

    CALL debug_init

wait_for_key:
    CALL scan_keys
    CP 255
    JR Z, wait_for_key   ; no key down yet

    CALL print_number    ; the key's number, 0-39
    LD A, 13
    RST 0x10

    RET

; Look at all eight half-rows of the keyboard.
; Output: A = row * 5 + column of the first key found (0-39), or 255 if none.
; Changes: B, C, D, E, flags
scan_keys:
    LD BC, 0xFEFE        ; B = the row selector, with a single 0 in it
    LD D, 0              ; D = the row number
scan_row:
    IN A, (C)            ; read this half-row: a pressed key is a 0 bit
    CPL                  ; flip it, so a pressed key is a 1 bit
    AND %00011111        ; keep only the five key bits
    JR NZ, key_found
    INC D                ; next row
    RLC B                ; move the 0 in B one place left. The carry is 0 only
    JR C, scan_row       ; when the 0 falls off the top: all eight rows are done
    LD A, 255
    RET
key_found:
    LD E, 0              ; E = the column number
find_column:
    SRL A                ; shift the lowest remaining bit into carry
    JR C, column_found
    INC E
    JR find_column
column_found:
    LD A, D
    ADD A, A
    ADD A, A             ; A = row * 4
    ADD A, D             ; A = row * 5
    ADD A, E             ; plus the column
    RET

    INCLUDE "debug_output.asm"
    END 0x8000
