; ==============================================================
; TP6 - Ejercicio 12 (VisUAL)
; Dado un vector de 16 words con signo, encuentra el elemento mas
; cercano a la media del vector.
;   1) suma todos los elementos y calcula media = suma / 16 (ASR #4)
;   2) recorre el vector buscando el minimo de |VECT[i] - media|
; Registros:
;   R0 = puntero, R1 = contador, R2 = suma / media, R3 = dato
;   R4 = |dato - media|, R5 = menor distancia, R6 = elemento mas cercano
; VisUAL no tiene division: como 16 = 2^4 se usa ASR #4.
; ==============================================================
VECT            dcd     12,-5,33,7,-20,48,15,9,-3,27,61,-8,4,18,22,-14
CERCANO         fill    4                   ; resultado en memoria
; ==============================================================
; 1) Media
                ldr     R0,=VECT
                mov     R1,#16
                mov     R2,#0               ; suma = 0
suma            ldr     R3,[R0],#4
                add     R2,R2,R3
                subs    R1,R1,#1
                bne     suma
                asr     R2,R2,#4            ; media = suma / 16
; 2) Elemento mas cercano
                ldr     R0,=VECT
                mov     R1,#16
                mvn     R5,#0x80000000      ; menor distancia = 0x7FFFFFFF
busca           ldr     R3,[R0],#4          ; dato = VECT[i]
                subs    R4,R3,R2            ; R4 = dato - media
                rsblt   R4,R4,#0            ; valor absoluto
                cmp     R4,R5
                movlt   R5,R4               ; nueva menor distancia
                movlt   R6,R3               ; nuevo elemento mas cercano
                subs    R1,R1,#1
                bne     busca
                ldr     R0,=CERCANO
                str     R6,[R0]
; Resultado: suma = 206, media = 12 (R2), elemento mas cercano = 12 (R6)
                end
; ==============================================================
