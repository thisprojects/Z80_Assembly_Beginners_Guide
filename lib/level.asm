; The level: delay in frames, type, x. A delay of 0 ends it. Type 0 nothing, 1 falls, 2 weaves, +128 formation
level:
    DEFB 30, 1, 24
    DEFB 30, 1, 80
    DEFB 30, 1, 136
    DEFB 90, 2, 60
    DEFB 40, 2, 110
    DEFB 100, 129, 40
    DEFB 80, 1, 150
    DEFB 20, 1, 10
    DEFB 90, 130, 36
    DEFB 120, 0, 0       ; a pause before it starts again
    DEFB 0
