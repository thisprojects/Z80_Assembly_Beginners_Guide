; Software Sprite Export
; Size: 16×16 (2x2 chars)
; Frames: 3
; Pre-shifts: 8 (0-7 pixels)
; Layout: a pixel row at a time, 3 mask/sprite pairs per row
; Mask: Interleaved (mask, sprite pairs)
; A 0 bit in the mask clears the screen: under the sprite and a one pixel outline.

boom_frame0_shift0:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $fc, $00, $3f, $00, $ff, $00
    defb $f0, $01, $0f, $80, $ff, $00
    defb $f0, $05, $0f, $a0, $ff, $00
    defb $e0, $03, $07, $c0, $ff, $00
    defb $e0, $0f, $07, $f0, $ff, $00
    defb $e0, $03, $07, $c0, $ff, $00
    defb $f0, $05, $0f, $a0, $ff, $00
    defb $f0, $01, $0f, $80, $ff, $00
    defb $fc, $00, $3f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift1:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $fe, $00, $1f, $00, $ff, $00
    defb $f8, $00, $07, $c0, $ff, $00
    defb $f8, $02, $07, $d0, $ff, $00
    defb $f0, $01, $03, $e0, $ff, $00
    defb $f0, $07, $03, $f8, $ff, $00
    defb $f0, $01, $03, $e0, $ff, $00
    defb $f8, $02, $07, $d0, $ff, $00
    defb $f8, $00, $07, $c0, $ff, $00
    defb $fe, $00, $1f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift2:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $0f, $00, $ff, $00
    defb $fc, $00, $03, $60, $ff, $00
    defb $fc, $01, $03, $68, $ff, $00
    defb $f8, $00, $01, $f0, $ff, $00
    defb $f8, $03, $01, $fc, $ff, $00
    defb $f8, $00, $01, $f0, $ff, $00
    defb $fc, $01, $03, $68, $ff, $00
    defb $fc, $00, $03, $60, $ff, $00
    defb $ff, $00, $0f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift3:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $87, $00, $ff, $00
    defb $fe, $00, $01, $30, $ff, $00
    defb $fe, $00, $01, $b4, $ff, $00
    defb $fc, $00, $00, $78, $ff, $00
    defb $fc, $01, $00, $fe, $ff, $00
    defb $fc, $00, $00, $78, $ff, $00
    defb $fe, $00, $01, $b4, $ff, $00
    defb $fe, $00, $01, $30, $ff, $00
    defb $ff, $00, $87, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift4:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $c3, $00, $ff, $00
    defb $ff, $00, $00, $18, $ff, $00
    defb $ff, $00, $00, $5a, $ff, $00
    defb $fe, $00, $00, $3c, $7f, $00
    defb $fe, $00, $00, $ff, $7f, $00
    defb $fe, $00, $00, $3c, $7f, $00
    defb $ff, $00, $00, $5a, $ff, $00
    defb $ff, $00, $00, $18, $ff, $00
    defb $ff, $00, $c3, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift5:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $e1, $00, $ff, $00
    defb $ff, $00, $80, $0c, $7f, $00
    defb $ff, $00, $80, $2d, $7f, $00
    defb $ff, $00, $00, $1e, $3f, $00
    defb $ff, $00, $00, $7f, $3f, $80
    defb $ff, $00, $00, $1e, $3f, $00
    defb $ff, $00, $80, $2d, $7f, $00
    defb $ff, $00, $80, $0c, $7f, $00
    defb $ff, $00, $e1, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift6:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $f0, $00, $ff, $00
    defb $ff, $00, $c0, $06, $3f, $00
    defb $ff, $00, $c0, $16, $3f, $80
    defb $ff, $00, $80, $0f, $1f, $00
    defb $ff, $00, $80, $3f, $1f, $c0
    defb $ff, $00, $80, $0f, $1f, $00
    defb $ff, $00, $c0, $16, $3f, $80
    defb $ff, $00, $c0, $06, $3f, $00
    defb $ff, $00, $f0, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame0_shift7:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $f8, $00, $7f, $00
    defb $ff, $00, $e0, $03, $1f, $00
    defb $ff, $00, $e0, $0b, $1f, $40
    defb $ff, $00, $c0, $07, $0f, $80
    defb $ff, $00, $c0, $1f, $0f, $e0
    defb $ff, $00, $c0, $07, $0f, $80
    defb $ff, $00, $e0, $0b, $1f, $40
    defb $ff, $00, $e0, $03, $1f, $00
    defb $ff, $00, $f8, $00, $7f, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift0:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $fc, $00, $7f, $00, $ff, $00
    defb $c4, $01, $63, $00, $ff, $00
    defb $c0, $11, $03, $08, $ff, $00
    defb $c0, $09, $03, $90, $ff, $00
    defb $e0, $05, $07, $20, $ff, $00
    defb $80, $02, $01, $40, $ff, $00
    defb $80, $3c, $01, $3c, $ff, $00
    defb $80, $02, $01, $40, $ff, $00
    defb $e0, $05, $07, $20, $ff, $00
    defb $c0, $09, $03, $90, $ff, $00
    defb $c0, $11, $03, $08, $ff, $00
    defb $c4, $00, $23, $80, $ff, $00
    defb $fe, $00, $3f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift1:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $fe, $00, $3f, $00, $ff, $00
    defb $e2, $00, $31, $80, $ff, $00
    defb $e0, $08, $01, $84, $ff, $00
    defb $e0, $04, $01, $c8, $ff, $00
    defb $f0, $02, $03, $90, $ff, $00
    defb $c0, $01, $00, $20, $ff, $00
    defb $c0, $1e, $00, $1e, $ff, $00
    defb $c0, $01, $00, $20, $ff, $00
    defb $f0, $02, $03, $90, $ff, $00
    defb $e0, $04, $01, $c8, $ff, $00
    defb $e0, $08, $01, $84, $ff, $00
    defb $e2, $00, $11, $40, $ff, $00
    defb $ff, $00, $1f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift2:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $1f, $00, $ff, $00
    defb $f1, $00, $18, $40, $ff, $00
    defb $f0, $04, $00, $42, $ff, $00
    defb $f0, $02, $00, $64, $ff, $00
    defb $f8, $01, $01, $48, $ff, $00
    defb $e0, $00, $00, $90, $7f, $00
    defb $e0, $0f, $00, $0f, $7f, $00
    defb $e0, $00, $00, $90, $7f, $00
    defb $f8, $01, $01, $48, $ff, $00
    defb $f0, $02, $00, $64, $ff, $00
    defb $f0, $04, $00, $42, $ff, $00
    defb $f1, $00, $08, $20, $ff, $00
    defb $ff, $00, $8f, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift3:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $8f, $00, $ff, $00
    defb $f8, $00, $8c, $20, $7f, $00
    defb $f8, $02, $00, $21, $7f, $00
    defb $f8, $01, $00, $32, $7f, $00
    defb $fc, $00, $00, $a4, $ff, $00
    defb $f0, $00, $00, $48, $3f, $00
    defb $f0, $07, $00, $87, $3f, $80
    defb $f0, $00, $00, $48, $3f, $00
    defb $fc, $00, $00, $a4, $ff, $00
    defb $f8, $01, $00, $32, $7f, $00
    defb $f8, $02, $00, $21, $7f, $00
    defb $f8, $00, $84, $10, $7f, $00
    defb $ff, $00, $c7, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift4:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $c7, $00, $ff, $00
    defb $fc, $00, $46, $10, $3f, $00
    defb $fc, $01, $00, $10, $3f, $80
    defb $fc, $00, $00, $99, $3f, $00
    defb $fe, $00, $00, $52, $7f, $00
    defb $f8, $00, $00, $24, $1f, $00
    defb $f8, $03, $00, $c3, $1f, $c0
    defb $f8, $00, $00, $24, $1f, $00
    defb $fe, $00, $00, $52, $7f, $00
    defb $fc, $00, $00, $99, $3f, $00
    defb $fc, $01, $00, $10, $3f, $80
    defb $fc, $00, $42, $08, $3f, $00
    defb $ff, $00, $e3, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift5:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $e3, $00, $ff, $00
    defb $fe, $00, $23, $08, $1f, $00
    defb $fe, $00, $00, $88, $1f, $40
    defb $fe, $00, $00, $4c, $1f, $80
    defb $ff, $00, $00, $29, $3f, $00
    defb $fc, $00, $00, $12, $0f, $00
    defb $fc, $01, $00, $e1, $0f, $e0
    defb $fc, $00, $00, $12, $0f, $00
    defb $ff, $00, $00, $29, $3f, $00
    defb $fe, $00, $00, $4c, $1f, $80
    defb $fe, $00, $00, $88, $1f, $40
    defb $fe, $00, $21, $04, $1f, $00
    defb $ff, $00, $f1, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift6:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $f1, $00, $ff, $00
    defb $ff, $00, $11, $04, $8f, $00
    defb $ff, $00, $00, $44, $0f, $20
    defb $ff, $00, $00, $26, $0f, $40
    defb $ff, $00, $80, $14, $1f, $80
    defb $fe, $00, $00, $09, $07, $00
    defb $fe, $00, $00, $f0, $07, $f0
    defb $fe, $00, $00, $09, $07, $00
    defb $ff, $00, $80, $14, $1f, $80
    defb $ff, $00, $00, $26, $0f, $40
    defb $ff, $00, $00, $44, $0f, $20
    defb $ff, $00, $10, $02, $8f, $00
    defb $ff, $00, $f8, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame1_shift7:
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $f8, $00, $ff, $00
    defb $ff, $00, $88, $02, $c7, $00
    defb $ff, $00, $80, $22, $07, $10
    defb $ff, $00, $80, $13, $07, $20
    defb $ff, $00, $c0, $0a, $0f, $40
    defb $ff, $00, $00, $04, $03, $80
    defb $ff, $00, $00, $78, $03, $78
    defb $ff, $00, $00, $04, $03, $80
    defb $ff, $00, $c0, $0a, $0f, $40
    defb $ff, $00, $80, $13, $07, $20
    defb $ff, $00, $80, $22, $07, $10
    defb $ff, $00, $88, $01, $47, $00
    defb $ff, $00, $fc, $00, $7f, $00
    defb $ff, $00, $ff, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift0:
    defb $1c, $00, $78, $00, $ff, $00
    defb $1c, $41, $78, $02, $ff, $00
    defb $00, $00, $40, $00, $ff, $00
    defb $83, $08, $c1, $10, $ff, $00
    defb $83, $20, $c1, $04, $ff, $00
    defb $8f, $00, $f1, $00, $ff, $00
    defb $1f, $00, $f8, $00, $ff, $00
    defb $1f, $40, $f8, $02, $ff, $00
    defb $1f, $00, $f8, $00, $ff, $00
    defb $8f, $00, $f1, $00, $ff, $00
    defb $83, $20, $c1, $04, $ff, $00
    defb $83, $08, $c1, $10, $ff, $00
    defb $02, $00, $00, $00, $ff, $00
    defb $1e, $40, $38, $82, $ff, $00
    defb $1e, $00, $38, $00, $ff, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift1:
    defb $8e, $00, $3c, $00, $7f, $00
    defb $8e, $20, $3c, $81, $7f, $00
    defb $80, $00, $20, $00, $7f, $00
    defb $c1, $04, $e0, $08, $ff, $00
    defb $c1, $10, $e0, $02, $ff, $00
    defb $c7, $00, $f8, $00, $ff, $00
    defb $8f, $00, $fc, $00, $7f, $00
    defb $8f, $20, $fc, $01, $7f, $00
    defb $8f, $00, $fc, $00, $7f, $00
    defb $c7, $00, $f8, $00, $ff, $00
    defb $c1, $10, $e0, $02, $ff, $00
    defb $c1, $04, $e0, $08, $ff, $00
    defb $81, $00, $00, $00, $7f, $00
    defb $8f, $20, $1c, $41, $7f, $00
    defb $8f, $00, $1c, $00, $7f, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift2:
    defb $c7, $00, $1e, $00, $3f, $00
    defb $c7, $10, $1e, $40, $3f, $80
    defb $c0, $00, $10, $00, $3f, $00
    defb $e0, $02, $f0, $04, $7f, $00
    defb $e0, $08, $f0, $01, $7f, $00
    defb $e3, $00, $fc, $00, $7f, $00
    defb $c7, $00, $fe, $00, $3f, $00
    defb $c7, $10, $fe, $00, $3f, $80
    defb $c7, $00, $fe, $00, $3f, $00
    defb $e3, $00, $fc, $00, $7f, $00
    defb $e0, $08, $f0, $01, $7f, $00
    defb $e0, $02, $f0, $04, $7f, $00
    defb $c0, $00, $80, $00, $3f, $00
    defb $c7, $10, $8e, $20, $3f, $80
    defb $c7, $00, $8e, $00, $3f, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift3:
    defb $e3, $00, $8f, $00, $1f, $00
    defb $e3, $08, $8f, $20, $1f, $40
    defb $e0, $00, $08, $00, $1f, $00
    defb $f0, $01, $78, $02, $3f, $00
    defb $f0, $04, $78, $00, $3f, $80
    defb $f1, $00, $fe, $00, $3f, $00
    defb $e3, $00, $ff, $00, $1f, $00
    defb $e3, $08, $ff, $00, $1f, $40
    defb $e3, $00, $ff, $00, $1f, $00
    defb $f1, $00, $fe, $00, $3f, $00
    defb $f0, $04, $78, $00, $3f, $80
    defb $f0, $01, $78, $02, $3f, $00
    defb $e0, $00, $40, $00, $1f, $00
    defb $e3, $08, $c7, $10, $1f, $40
    defb $e3, $00, $c7, $00, $1f, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift4:
    defb $f1, $00, $c7, $00, $8f, $00
    defb $f1, $04, $c7, $10, $8f, $20
    defb $f0, $00, $04, $00, $0f, $00
    defb $f8, $00, $3c, $81, $1f, $00
    defb $f8, $02, $3c, $00, $1f, $40
    defb $f8, $00, $ff, $00, $1f, $00
    defb $f1, $00, $ff, $00, $8f, $00
    defb $f1, $04, $ff, $00, $8f, $20
    defb $f1, $00, $ff, $00, $8f, $00
    defb $f8, $00, $ff, $00, $1f, $00
    defb $f8, $02, $3c, $00, $1f, $40
    defb $f8, $00, $3c, $81, $1f, $00
    defb $f0, $00, $20, $00, $0f, $00
    defb $f1, $04, $e3, $08, $8f, $20
    defb $f1, $00, $e3, $00, $8f, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift5:
    defb $f8, $00, $e3, $00, $c7, $00
    defb $f8, $02, $e3, $08, $c7, $10
    defb $f8, $00, $02, $00, $07, $00
    defb $fc, $00, $1e, $40, $0f, $80
    defb $fc, $01, $1e, $00, $0f, $20
    defb $fc, $00, $7f, $00, $8f, $00
    defb $f8, $00, $ff, $00, $c7, $00
    defb $f8, $02, $ff, $00, $c7, $10
    defb $f8, $00, $ff, $00, $c7, $00
    defb $fc, $00, $7f, $00, $8f, $00
    defb $fc, $01, $1e, $00, $0f, $20
    defb $fc, $00, $1e, $40, $0f, $80
    defb $f8, $00, $10, $00, $07, $00
    defb $f8, $02, $f1, $04, $c7, $10
    defb $f8, $00, $f1, $00, $c7, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift6:
    defb $fc, $00, $71, $00, $e3, $00
    defb $fc, $01, $71, $04, $e3, $08
    defb $fc, $00, $01, $00, $03, $00
    defb $fe, $00, $0f, $20, $07, $40
    defb $fe, $00, $0f, $80, $07, $10
    defb $fe, $00, $3f, $00, $c7, $00
    defb $fc, $00, $7f, $00, $e3, $00
    defb $fc, $01, $7f, $00, $e3, $08
    defb $fc, $00, $7f, $00, $e3, $00
    defb $fe, $00, $3f, $00, $c7, $00
    defb $fe, $00, $0f, $80, $07, $10
    defb $fe, $00, $0f, $20, $07, $40
    defb $fc, $00, $08, $00, $03, $00
    defb $fc, $01, $78, $02, $e3, $08
    defb $fc, $00, $78, $00, $e3, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frame2_shift7:
    defb $fe, $00, $38, $00, $f1, $00
    defb $fe, $00, $38, $82, $f1, $04
    defb $fe, $00, $00, $00, $81, $00
    defb $ff, $00, $07, $10, $83, $20
    defb $ff, $00, $07, $40, $83, $08
    defb $ff, $00, $1f, $00, $e3, $00
    defb $fe, $00, $3f, $00, $f1, $00
    defb $fe, $00, $3f, $80, $f1, $04
    defb $fe, $00, $3f, $00, $f1, $00
    defb $ff, $00, $1f, $00, $e3, $00
    defb $ff, $00, $07, $40, $83, $08
    defb $ff, $00, $07, $10, $83, $20
    defb $fe, $00, $04, $00, $01, $00
    defb $fe, $00, $3c, $81, $71, $04
    defb $fe, $00, $3c, $00, $71, $00
    defb $ff, $00, $ff, $00, $ff, $00

boom_frames:
    defw boom_frame0_shift0
    defw boom_frame1_shift0
    defw boom_frame2_shift0
boom_frame_count: equ 3

boom_frame0_shifts:
    defw boom_frame0_shift0
    defw boom_frame0_shift1
    defw boom_frame0_shift2
    defw boom_frame0_shift3
    defw boom_frame0_shift4
    defw boom_frame0_shift5
    defw boom_frame0_shift6
    defw boom_frame0_shift7
boom_frame1_shifts:
    defw boom_frame1_shift0
    defw boom_frame1_shift1
    defw boom_frame1_shift2
    defw boom_frame1_shift3
    defw boom_frame1_shift4
    defw boom_frame1_shift5
    defw boom_frame1_shift6
    defw boom_frame1_shift7
boom_frame2_shifts:
    defw boom_frame2_shift0
    defw boom_frame2_shift1
    defw boom_frame2_shift2
    defw boom_frame2_shift3
    defw boom_frame2_shift4
    defw boom_frame2_shift5
    defw boom_frame2_shift6
    defw boom_frame2_shift7

boom_attr:
    defb $46, $46
    defb $46, $46
