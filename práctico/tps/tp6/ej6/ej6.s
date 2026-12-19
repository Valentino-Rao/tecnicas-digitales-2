; ==============================================================
; TP6 - Ejercicio 6 (VisUAL)
; Suma de los primeros 100 numeros naturales (1 + 2 + ... + 100)
; Estructura for. R0 = i, R1 = sum
;   sum = 0;
;   for (i = 1; i <= 100; i++) sum = sum + i;
; Nota: el codigo C de ayuda de la consigna va de 0 a 99 y da
; 4950; para sumar los numeros del 1 al 100 el lazo va de 1 a 100.
; ==============================================================
                mov     R0,#1               ; i = 1
                mov     R1,#0               ; sum = 0
loop            cmp     R0,#100             ; i <= 100 ?
                bgt     salir
                add     R1,R1,R0            ; sum = sum + i
                add     R0,R0,#1            ; i++
                b       loop
; Resultado: R1 = 5050 = 0x13BA  (= 100*101/2)
salir           end
; ==============================================================
