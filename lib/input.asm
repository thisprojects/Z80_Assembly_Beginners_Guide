; Keys (O P Q A SPACE) and Kempston joystick, from Chapter 22

; out: A = keys and joystick together, bits as for read_keys
read_input:
    CALL read_keys       ; E = keys
    IN A, (31)           ; Kempston: bits right, left, down, up, fire; 1 = pressed
    CP 32
    JR NC, no_joystick   ; bits 5 to 7 set: nothing is plugged in
    BIT 1, A
    JR Z, joy_right
    SET 0, E             ; left
joy_right:
    BIT 0, A
    JR Z, joy_up
    SET 1, E             ; right
joy_up:
    BIT 3, A
    JR Z, joy_down
    SET 2, E             ; up
joy_down:
    BIT 2, A
    JR Z, joy_fire
    SET 3, E             ; down
joy_fire:
    BIT 4, A
    JR Z, no_joystick
    SET 4, E             ; fire
no_joystick:
    LD A, E
    RET

; out: A = what is held. Bit 0 left, 1 right, 2 up, 3 down, 4 fire; 1 = pressed
; changes BC and E
read_keys:
    LD E, 0
    LD BC, 0xDFFE        ; P O I U Y
    IN A, (C)
    BIT 1, A             ; O
    JR NZ, not_left
    SET 0, E
not_left:
    BIT 0, A             ; P
    JR NZ, not_right
    SET 1, E
not_right:
    LD BC, 0xFBFE        ; Q W E R T
    IN A, (C)
    BIT 0, A             ; Q
    JR NZ, not_up
    SET 2, E
not_up:
    LD BC, 0xFDFE        ; A S D F G
    IN A, (C)
    BIT 0, A             ; A
    JR NZ, not_down
    SET 3, E
not_down:
    LD BC, 0x7FFE        ; SPACE SYMBOL M N B
    IN A, (C)
    BIT 0, A             ; SPACE
    JR NZ, not_fire
    SET 4, E
not_fire:
    LD A, E
    RET
