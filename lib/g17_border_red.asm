    ORG 0x8000

    LD A, 2              ; 2 = red
    OUT (0xFE), A        ; port 0xFE sets the border
forever:
    JR forever           ; stay here, so BASIC cannot change it back

    END 0x8000
