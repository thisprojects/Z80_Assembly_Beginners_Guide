    ORG 0x8000

    XOR A
    OUT (254), A         ; a black border
    LD HL, title_scr
    LD DE, 0x4000
    LD BC, 6912          ; a whole screen: pixels and colours
    LDIR
done:
    JR done

title_scr:
    INCBIN "title.scr"

    END 0x8000
