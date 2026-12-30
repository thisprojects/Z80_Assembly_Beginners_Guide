; Software Sprite Export
; Size: 8×8 (1x1 chars)
; Frames: 1
; Pre-shifts: 8 (0-7 pixels)
; Layout: a pixel row at a time, 2 bytes per row

bullet_frame0_shift0:
    defb $18, $00
    defb $3c, $00
    defb $3c, $00
    defb $18, $00
    defb $18, $00
    defb $18, $00
    defb $00, $00
    defb $24, $00

bullet_frame0_shift1:
    defb $0c, $00
    defb $1e, $00
    defb $1e, $00
    defb $0c, $00
    defb $0c, $00
    defb $0c, $00
    defb $00, $00
    defb $12, $00

bullet_frame0_shift2:
    defb $06, $00
    defb $0f, $00
    defb $0f, $00
    defb $06, $00
    defb $06, $00
    defb $06, $00
    defb $00, $00
    defb $09, $00

bullet_frame0_shift3:
    defb $03, $00
    defb $07, $80
    defb $07, $80
    defb $03, $00
    defb $03, $00
    defb $03, $00
    defb $00, $00
    defb $04, $80

bullet_frame0_shift4:
    defb $01, $80
    defb $03, $c0
    defb $03, $c0
    defb $01, $80
    defb $01, $80
    defb $01, $80
    defb $00, $00
    defb $02, $40

bullet_frame0_shift5:
    defb $00, $c0
    defb $01, $e0
    defb $01, $e0
    defb $00, $c0
    defb $00, $c0
    defb $00, $c0
    defb $00, $00
    defb $01, $20

bullet_frame0_shift6:
    defb $00, $60
    defb $00, $f0
    defb $00, $f0
    defb $00, $60
    defb $00, $60
    defb $00, $60
    defb $00, $00
    defb $00, $90

bullet_frame0_shift7:
    defb $00, $30
    defb $00, $78
    defb $00, $78
    defb $00, $30
    defb $00, $30
    defb $00, $30
    defb $00, $00
    defb $00, $48

bullet_frames:
    defw bullet_frame0_shift0
bullet_frame_count: equ 1

bullet_frame0_shifts:
    defw bullet_frame0_shift0
    defw bullet_frame0_shift1
    defw bullet_frame0_shift2
    defw bullet_frame0_shift3
    defw bullet_frame0_shift4
    defw bullet_frame0_shift5
    defw bullet_frame0_shift6
    defw bullet_frame0_shift7

bullet_attr:
    defb $46
