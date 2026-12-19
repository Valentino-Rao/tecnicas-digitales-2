; ==============================================================
; TP6 - Ejercicio 13 (VisUAL)
; Subrutinas de comparacion: devuelven R0 = 1 si la condicion es
; verdadera y R0 = 0 si es falsa.
;   func1: R1 < 100  y  R1 > 20
;   func2: R1 < 100  o  R2 > 20
;   func3: R1 = 10   o  R1 = 15  o  R1 = 20
;   func4: R1 = 10   y  R2 = 15  y  R3 = 20
; Cada resultado se copia a R4-R7 para verlos todos al final.
; ==============================================================
                mov     R1,#10              ; parametros de las funciones
                mov     R2,#45
                mov     R3,#20
                bl      func1
                mov     R4,R0               ; R4 = func1 -> 0 (10 no es > 20)
                bl      func2
                mov     R5,R0               ; R5 = func2 -> 1 (10 < 100)
                bl      func3
                mov     R6,R0               ; R6 = func3 -> 1 (R1 = 10)
                bl      func4
                mov     R7,R0               ; R7 = func4 -> 0 (R2 != 15)
                end
; ==============================================================
; func1: AND -> la primera condicion falsa sale con R0 = 0
; ==============================================================
func1           mov     R0,#0
                cmp     R1,#100
                bge     salir1              ; R1 >= 100: falso
                cmp     R1,#20
                ble     salir1              ; R1 <= 20: falso
                mov     R0,#1               ; ambas verdaderas
salir1          mov     PC,LR
; ==============================================================
; func2: OR -> la primera condicion verdadera sale con R0 = 1
; ==============================================================
func2           mov     R0,#1
                cmp     R1,#100
                blt     salir2              ; R1 < 100: verdadero
                cmp     R2,#20
                bgt     salir2              ; R2 > 20: verdadero
                mov     R0,#0               ; ninguna verdadera
salir2          mov     PC,LR
; ==============================================================
; func3: OR de igualdades
; ==============================================================
func3           mov     R0,#1
                cmp     R1,#10
                beq     salir3
                cmp     R1,#15
                beq     salir3
                cmp     R1,#20
                beq     salir3
                mov     R0,#0
salir3          mov     PC,LR
; ==============================================================
; func4: AND de igualdades
; ==============================================================
func4           mov     R0,#0
                cmp     R1,#10
                bne     salir4
                cmp     R2,#15
                bne     salir4
                cmp     R3,#20
                bne     salir4
                mov     R0,#1
salir4          mov     PC,LR
; ==============================================================
