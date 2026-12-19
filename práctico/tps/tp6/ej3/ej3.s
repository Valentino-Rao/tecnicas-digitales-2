; ==============================================================
; TP6 - Ejercicio 3 (VisUAL)
; Analiza el bit numero R4 del registro R3. Si ese bit es 0
; activa la alarma escribiendo un 1 en el bit 16 de R6.
;   R3 = registro a analizar, R4 = numero de bit
;   R6 = salida de alarma,    R0 = mascara auxiliar
; ==============================================================
                mov     R3,#0x0D            ; R3 = 0b1101 (el bit 1 vale 0)
                mov     R4,#1               ; analizar el bit 1
                mov     R6,#0               ; alarma apagada
                mov     R0,#1
                lsl     R0,R0,R4            ; mascara = 1 << R4
                tst     R3,R0               ; Z = 1 si el bit analizado es 0
                bne     salir               ; bit en 1: no hay alarma
                mov     R0,#1
                orr     R6,R6,R0,lsl #16    ; bit 16 de R6 = 1 (alarma)
; Resultado: R6 = 0x00010000
salir           end
; ==============================================================
