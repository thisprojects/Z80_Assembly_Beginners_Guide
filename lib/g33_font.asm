    ORG 0x8000

    CALL double_init
    LD B, 10
    LD C, 11
    LD HL, title
    CALL draw_text
    LD B, 13
    LD HL, digits
    LD C, 11
    CALL draw_text
    CALL flip            ; show what was drawn
done:
    JR done

title:  DEFM "COMET RUN"
        DEFB 0
digits: DEFM "0123456789"
        DEFB 0

    INCLUDE "font.asm"
    INCLUDE "screen128.asm"

    END 0x8000
