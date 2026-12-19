; ==============================================================
; TP6 - Ejercicio 10 (VisUAL)
; Suma los words sin signo de VECTW ubicados en las posiciones
; que indica el vector de 20 bytes VECTB. Resultado en R1.
;   R0 = puntero a VECTB, R1 = suma, R2 = direccion de VECTW
;   R3 = indice leido,    R4 = dato, R5 = bytes restantes
; ==============================================================
VECTB           dcb     1,3,2,0,2,4,5,6,7,1,0,3,9,8,2,5,4,6,7,9   ; 20 indices
VECTW           dcd     1,111,222,333,444,555,666,777,888,999      ; 10 words
; ==============================================================
                ldr     R0,=VECTB
                ldr     R2,=VECTW
                mov     R1,#0               ; suma = 0
                mov     R5,#20              ; cantidad de indices
loop            cmp     R5,#0
                beq     salir
                ldrb    R3,[R0],#1          ; indice = VECTB[i] (1 byte)
                ldr     R4,[R2,R3,lsl #2]   ; dato = VECTW[indice] (indice*4)
                add     R1,R1,R4            ; suma sin signo
                sub     R5,R5,#1
                b       loop
; Resultado: R1 = 9326 (0x246E)
salir           end
; ==============================================================
