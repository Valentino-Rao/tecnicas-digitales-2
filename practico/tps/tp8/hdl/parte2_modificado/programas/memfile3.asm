@ memfile3.asm
@ TP8 - Programa de prueba de la catedra: CMP, shifter, EOR y LDRB.
@ Parte del memfile2.asm del ejercicio y agrega una prueba por cada
@ modificacion. Cada prueba guarda su resultado con un STR en una direccion
@ distinta; el testbench (tb_tp8.sv) compara todas las escrituras con
@ memfile3.exp. La ultima escritura es M[100] <- 7, como en el libro.

        .syntax unified
        .arm
        .text
@ --- base del ejercicio de referencia: EOR (inmediato) y LDRB -------------
MAIN:   SUB   R0, R15, R15          @ R0  = 0
        ADD   R1, R0, #255          @ R1  = 0x000000FF
        ADD   R2, R1, R1            @ R2  = 0x000001FE
        STR   R2, [R0, #196]        @ (1)  M[0xC4] = 0x000001FE
        EOR   R3, R1, #77           @ R3  = 0xFF ^ 0x4D = 0xB2      EOR inm.
        AND   R4, R3, #0x1F         @ R4  = 0x12
        ADD   R5, R3, R4            @ R5  = 0xC4
        LDRB  R6, [R5]              @ R6  = 0xFE                    LDRB byte 0
        LDRB  R7, [R5, #1]          @ R7  = 0x01                    LDRB byte 1
@ --- shifter: los cuatro tipos de desplazamiento ---------------------------
        ADD   R8, R0, R6, LSL #4    @ R8  = 0x00000FE0              LSL
        STR   R8, [R0, #200]        @ (2)  M[0xC8] = 0x00000FE0
        ORR   R9, R0, R8, LSR #8    @ R9  = 0x0000000F              LSR
        STR   R9, [R0, #204]        @ (3)  M[0xCC] = 0x0000000F
        SUB   R10, R0, R1           @ R10 = 0xFFFFFF01 (-255)
        ADD   R11, R0, R10, ASR #4  @ R11 = 0xFFFFFFF0 (-16)        ASR
        STR   R11, [R0, #208]       @ (4)  M[0xD0] = 0xFFFFFFF0
        ADD   R12, R0, R1, ROR #8   @ R12 = 0xFF000000              ROR
        STR   R12, [R0, #212]       @ (5)  M[0xD4] = 0xFF000000
        LSL   R12, R1, #2           @ R12 = 0x000003FC   (MOV R12, R1, LSL #2)
        STR   R12, [R0, #216]       @ (6)  M[0xD8] = 0x000003FC
@ --- EOR con registro desplazado -------------------------------------------
        EOR   R9, R1, R1, LSL #8    @ R9  = 0xFF ^ 0xFF00 = 0x0000FFFF
        STR   R9, [R0, #220]        @ (7)  M[0xDC] = 0x0000FFFF
@ --- arma 0x12345678 con ORR + LSL y lee sus bytes altos con LDRB ----------
        ADD   R9, R0, #0x12
        ADD   R10, R0, #0x34
        ORR   R9, R10, R9, LSL #8   @ R9  = 0x00001234
        ADD   R10, R0, #0x56
        ORR   R9, R10, R9, LSL #8   @ R9  = 0x00123456
        ADD   R10, R0, #0x78
        ORR   R9, R10, R9, LSL #8   @ R9  = 0x12345678
        STR   R9, [R0, #224]        @ (8)  M[0xE0] = 0x12345678
        LDRB  R11, [R0, #226]       @ R11 = 0x34                    LDRB byte 2
        LDRB  R12, [R0, #227]       @ R12 = 0x12                    LDRB byte 3
        ADD   R11, R11, R12, LSL #8 @ R11 = 0x00001234
        STR   R11, [R0, #228]       @ (9)  M[0xE4] = 0x00001234
        LDR   R13, [R0, #224]       @ R13 = 0x12345678   LDR de palabra sigue andando
        ADD   R13, R0, R13, ROR #16 @ R13 = 0x56781234
        STR   R13, [R0, #232]       @ (10) M[0xE8] = 0x56781234
@ --- CMP: flags y ejecucion condicional --------------------------------------
        ADD   R2, R0, #1            @ R2  = 1
        CMP   R6, R7                @ 0xFE - 0x01 > 0  -> NZCV = 0010
        ADDGT R2, R2, #2            @ se ejecuta (GT)   R2 = 3
        ADDLE R2, R2, #4            @ no se ejecuta
        CMP   R8, R6, LSL #4        @ 0xFE0 - 0xFE0 = 0 -> NZCV = 0110 (CMP + shifter)
        ADDEQ R2, R2, #8            @ se ejecuta (EQ)   R2 = 11
        ADDNE R2, R2, #32           @ no se ejecuta
        CMP   R7, R6                @ 0x01 - 0xFE < 0 -> NZCV = 1000
        ADDLT R2, R2, #16           @ se ejecuta (LT)   R2 = 27
        ADDCS R2, R2, #4            @ no se ejecuta (hubo prestamo, C = 0)
        ADDCC R2, R2, #64           @ se ejecuta (CC)   R2 = 91
        ADDMI R2, R2, #128          @ se ejecuta (MI)   R2 = 219 = 0xDB
        STR   R2, [R0, #236]        @ (11) M[0xEC] = 0x000000DB
        STR   R0, [R0, #240]        @ (12) M[0xF0] = 0  (CMP no escribio R0)
@ --- EORS + salto condicional y escritura final ------------------------------
        EORS  R14, R6, #0xFE        @ R14 = 0 -> Z = 1
        BEQ   FIN                   @ se toma
        STR   R1, [R0, #100]        @ camino de error: M[100] = 0xFF
        B     MAIN
FIN:    ADD   R3, R0, #7            @ R3  = 7
        STR   R3, [R0, #100]        @ (13) M[0x64] = 7   -> fin de la prueba
