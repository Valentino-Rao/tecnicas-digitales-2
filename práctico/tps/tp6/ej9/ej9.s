; ==============================================================
; TP6 - Ejercicio 9 (VisUAL)
; Busca el mayor elemento del vector VECT (words con signo)
;   VECT = [1,3,6,7,12,34,5,76,2,0]
;   R0 = puntero, R1 = elementos restantes, R2 = mayor, R3 = dato
; ==============================================================
VECT            dcd     1,3,6,7,12,34,5,76,2,0
MAYOR           fill    4                   ; resultado en memoria
; ==============================================================
                ldr     R0,=VECT
                mov     R1,#10              ; tamano del vector
                ldr     R2,[R0],#4          ; mayor = VECT[0]
                sub     R1,R1,#1
loop            cmp     R1,#0               ; quedan elementos?
                beq     salir
                ldr     R3,[R0],#4          ; dato = VECT[i]
                cmp     R3,R2
                movgt   R2,R3               ; si dato > mayor: mayor = dato
                sub     R1,R1,#1
                b       loop
salir           ldr     R0,=MAYOR
                str     R2,[R0]             ; guarda el mayor en memoria
; Resultado: R2 = MAYOR = 76 (0x4C)
                end
; ==============================================================
