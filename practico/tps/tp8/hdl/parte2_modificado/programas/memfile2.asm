@ memfile2.asm
@ Programa de prueba del ejercicio de referencia (Harris & Harris, Lab 9,
@ 3 April 2014) para EOR y LDRB. Sin cambios, salvo la sintaxis de GNU as.
@ Resultado esperado: M[196] <- 0x1FE y, al final, M[128] <- 0xFE.

        .syntax unified
        .arm
        .text
MAIN:   SUB   R0, R15, R15        @ R0 = 0
        ADD   R1, R0, #255        @ R1 = 0xFF
        ADD   R2, R1, R1          @ R2 = 0x1FE
        STR   R2, [R0, #196]      @ M[196] = 0x1FE
        EOR   R3, R1, #77         @ R3 = 0xFF ^ 0x4D = 0xB2
        AND   R4, R3, #0x1F       @ R4 = 0x12
        ADD   R5, R3, R4          @ R5 = 0xC4 = 196
        LDRB  R6, [R5]            @ R6 = byte 0 de M[196] = 0xFE
        LDRB  R7, [R5, #1]        @ R7 = byte 1 de M[196] = 0x01
        SUBS  R0, R6, R7          @ R0 = 0xFD > 0
        BLT   MAIN                @ no se toma
        BGT   HERE                @ se toma
        STR   R1, [R4, #110]      @ no se ejecuta
        B     MAIN                @ no se ejecuta
HERE:   STR   R6, [R4, #110]      @ M[18 + 110 = 128] = 0xFE
