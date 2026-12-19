; ==============================================================
; TP6 - Ejercicio 4 (VisUAL)
; Estructura switch-case. R0 = var, R1 = num
;   switch (var) {
;     case 1:  num = num * 2; break;
;     case 2:  num = num * 4; break;
;     case 3:  num = num * 8; break;
;     default: num = -1;
;   }
; Las multiplicaciones por potencias de 2 se hacen con LSL.
; ==============================================================
                mov     R0,#2               ; var (probar con 1, 2, 3 y otro)
                mov     R1,#3               ; num
comp1           cmp     R0,#1               ; case 1
                bne     comp2
                lsl     R1,R1,#1            ; num = num * 2
                b       salir
comp2           cmp     R0,#2               ; case 2
                bne     comp3
                lsl     R1,R1,#2            ; num = num * 4
                b       salir
comp3           cmp     R0,#3               ; case 3
                bne     default
                lsl     R1,R1,#3            ; num = num * 8
                b       salir
default         mvn     R1,#0               ; num = -1 (MVN de 0 = 0xFFFFFFFF)
; Resultado con var=2, num=3: R1 = 12
salir           end
; ==============================================================
