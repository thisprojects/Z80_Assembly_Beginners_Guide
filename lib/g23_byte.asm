    ORG 0x8000

    CALL 0x0DAF          ; ROM: clear the screen
    LD A, %10101010      ; one bit for each pixel
    LD (0x4000), A       ; the top left of the screen
    RET

    END 0x8000
