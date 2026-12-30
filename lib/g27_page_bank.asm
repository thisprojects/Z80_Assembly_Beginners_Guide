BANKM EQU 0x5B5C          ; a copy of the last value sent to port 0x7FFD

    ORG 0x8000

    LD A, 2
    CALL 0x1601          ; ROM: print to the screen
    CALL 0x0DAF          ; ROM: clear it
    LD A, 'A'
    LD (0xC000), A       ; bank 0 is there to start with
    LD A, 1
    CALL set_bank
    LD A, 'B'
    LD (0xC000), A       ; the same address, a different bank
    LD A, 0
    CALL set_bank
    LD A, (0xC000)
    RST 0x10             ; what bank 0 holds
    LD A, 1
    CALL set_bank
    LD A, (0xC000)
    LD D, A
    LD A, 0
    CALL set_bank        ; leave bank 0 paged in, as BASIC expects
    LD A, D
    RST 0x10             ; what bank 1 holds
    RET

; page RAM bank A (0-7) in at 0xC000    changes A, E, BC
set_bank:
    DI                   ; keep the copy and the port in step
    LD E, A
    LD A, (BANKM)
    AND 0xF8             ; keep the other bits
    OR E
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    EI
    RET

    END 0x8000
