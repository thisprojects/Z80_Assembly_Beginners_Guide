    ORG 0x8000

    CALL debug_init

    ; In the character set, 'A' is %01000001 (65) and 'a' is %01100001 (97):
    ; upper and lower case differ only in bit 5.

    ; --- AND clears bit 5: 'a' becomes 'A' ---
    LD HL, label_and
    CALL print_string
    LD A, 'a'            ; A = %01100001 (97)
    AND %11011111        ; Force bit 5 to 0, keep all the others
    RST 0x10             ; A is now %01000001 (65). Prints: A
    LD A, 13
    RST 0x10

    ; --- OR sets bit 5: 'A' becomes 'a' ---
    LD HL, label_or
    CALL print_string
    LD A, 'A'            ; A = %01000001 (65)
    OR %00100000         ; Force bit 5 to 1, leave the others alone
    RST 0x10             ; A is now %01100001 (97). Prints: a
    LD A, 13
    RST 0x10

    ; --- XOR flips bit 5: twice gets you back to where you started ---
    LD HL, label_xor
    CALL print_string
    LD A, 'a'            ; A = %01100001
    XOR %00100000        ; Flip bit 5: A = %01000001, the letter 'A'
    XOR %00100000        ; Flip it again: back to %01100001, the letter 'a'
    RST 0x10             ; Prints: a
    LD A, 13
    RST 0x10

    ; --- CPL builds the opposite mask ---
    LD HL, label_cpl
    CALL print_string
    LD A, %00100000      ; Only bit 5
    CPL                  ; A = %11011111: every bit EXCEPT bit 5
    LD B, A              ; Keep that mask in B
    LD A, 'h'
    AND B                ; Clear bit 5: A = 'H'
    RST 0x10             ; Prints: H
    LD A, 13
    RST 0x10

    ; --- RES, SET and BIT name the bit directly ---
    LD HL, label_res
    CALL print_string
    LD A, 'a'            ; %01100001
    RES 5, A             ; Clear bit 5: 'A' (same as AND %11011111)
    RST 0x10             ; Prints: A
    LD A, 13
    RST 0x10

    LD HL, label_set
    CALL print_string
    LD A, 'A'            ; %01000001
    SET 5, A             ; Set bit 5: 'a' (same as OR %00100000)
    RST 0x10             ; Prints: a
    LD A, 13
    RST 0x10

    LD HL, label_bit
    CALL print_string
    LD A, 'q'
    BIT 5, A             ; Z is set if bit 5 is 0 (upper case)
    JR Z, is_upper
    LD HL, msg_lower
    JR show_case
is_upper:
    LD HL, msg_upper
show_case:
    CALL print_string    ; Prints: lower
    LD A, 13
    RST 0x10

    ; --- Change a bit in memory without going through A ---
    LD HL, label_mem
    CALL print_string
    LD HL, text          ; HL = the address of the string
    RES 5, (HL)          ; Clear bit 5 of the first character: 'h' becomes 'H'
    LD HL, text
    CALL print_string    ; Prints: Hello
    LD A, 13
    RST 0x10

    RET

text:        DB "hello", 0

label_and:   DB "AND:    ", 0
label_or:    DB "OR:     ", 0
label_xor:   DB "XOR:    ", 0
label_cpl:   DB "CPL:    ", 0
label_res:   DB "RES:    ", 0
label_set:   DB "SET:    ", 0
label_bit:   DB "BIT:    ", 0
label_mem:   DB "memory: ", 0
msg_upper:   DB "upper", 0
msg_lower:   DB "lower", 0

    INCLUDE "debug_output.asm"
    END 0x8000
