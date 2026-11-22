    ORG 0x8000

    CALL debug_init

    ; --- result = (a + b) * 2 - c, one instruction at a time ---
    LD A, 10             ; a
    LD B, 5              ; b
    ADD A, B             ; A = a + b = 15
    ADD A, A             ; A = (a + b) * 2 = 30
    LD B, 4              ; c
    SUB B                ; A = (a + b) * 2 - c = 26
    CALL print_number    ; Prints: 26
    LD A, 13
    RST 0x10

    ; --- What happens when the answer does not fit in a byte ---
    LD A, 200
    ADD A, 100           ; 300 does not fit: A wraps around to 300 - 256
                         ; (and the carry flag is set)
    CALL print_number    ; Prints: 44
    LD A, 13
    RST 0x10

    RET

    INCLUDE "debug_output.asm"
    END 0x8000
