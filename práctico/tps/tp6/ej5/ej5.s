; ==============================================================
; TP6 - Ejercicio 5 (VisUAL)
; Estructura while. R0 = num, R1 = count
;   num = 20;  count = 0;
;   while (num > 1) { num = num / 2; count = count + 1; }
; La division por 2 se hace con ASR (corrimiento aritmetico,
; respeta el signo porque num es un entero con signo).
; ==============================================================
                mov     R0,#20              ; num = 20
                mov     R1,#0               ; count = 0
loop            cmp     R0,#1               ; num > 1 ?
                ble     salir               ; si num <= 1 termina
                asr     R0,R0,#1            ; num = num / 2
                add     R1,R1,#1            ; count++
                b       loop
; Resultado: 20 -> 10 -> 5 -> 2 -> 1  =>  R0 = 1, R1 = 4
salir           end
; ==============================================================
