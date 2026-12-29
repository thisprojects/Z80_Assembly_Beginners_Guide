    ORG 0x8000

loop:
    LD BC, 0xDFFE        ; the half-row P O I U Y
    IN A, (C)
    LD E, 0              ; black
    BIT 0, A             ; P is bit 0, and 0 means pressed
    JR NZ, show
    LD E, 2              ; red
show:
    LD A, E
    OUT (0xFE), A
    JR loop

    END 0x8000
