; Experiment 2 (intent 0.3): can one pasmo --tapbas tape fill memory past 0xC000, and is it still there after the
; hidden screen (bank 7) has been paged in over it?  Run on a 128K.  Every line should say OK.

BANKM EQU 0x5B5C

    ORG 0x8000

    LD A, 2
    CALL 0x1601
    CALL 0x0DAF
    CALL check               ; 1: loaded into the bank that was paged in
    CALL in_bank             ; 2: code that was loaded up there runs
    LD A, 7
    CALL page
    LD HL, 0xC000
    LD DE, 0xC001
    LD BC, 6911
    LD (HL), 0
    LDIR                     ; draw all over the hidden screen
    LD A, 0
    CALL page
    CALL check               ; 3: bank 0 is untouched
    CALL in_bank             ; 4: and still runs
    RET

page:                        ; A = bank to have at 0xC000
    DI
    LD E, A
    LD A, (BANKM)
    AND 0xF8
    OR E
    LD (BANKM), A
    LD BC, 0x7FFD
    OUT (C), A
    EI
    RET

check:                       ; the two markers, near each end of the upper 16K
    LD HL, (low_marker)
    LD DE, 0x1234
    OR A
    SBC HL, DE
    JR NZ, bad
    LD HL, (high_marker)
    LD DE, 0xBEEF
    OR A
    SBC HL, DE
    JR NZ, bad
say_ok:
    LD HL, ok_text
    JR say
bad:
    LD HL, bad_text
say:
    LD A, (HL)
    OR A
    RET Z
    RST 0x10
    INC HL
    JR say

ok_text:  DEFB "OK", 13, 0
bad_text: DEFB "BAD", 13, 0

    DEFS 0xC000 - $          ; padding, so that what follows lands in bank 0
low_marker:  DEFW 0x1234
in_bank:     JP say_ok
    DEFS 0xFFF0 - $
high_marker: DEFW 0xBEEF

    END 0x8000
