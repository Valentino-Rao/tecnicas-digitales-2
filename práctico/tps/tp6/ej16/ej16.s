; ==============================================================
; TP6 - Ejercicio 16 (VisUAL)
;   void notaMayor(int notasPrimero[], int notasSegundo[],
;                  int notasMayores[], int size)
; Compara elemento a elemento las notas del primer y segundo
; parcial y guarda la mayor en notasMayores.
; ==============================================================
; Datos en memoria
; ==============================================================
notasPrimero    dcd     6,7,9,5
notasSegundo    dcd     3,4,7,8
notasMayores    fill    16                  ; 4 words reservados
size            dcd     4
; ==============================================================
; b) Programa principal
;   R0 = notasPrimero, R1 = notasSegundo, R2 = notasMayores, R3 = size
; ==============================================================
                ldr     R0,=notasPrimero
                ldr     R1,=notasSegundo
                ldr     R2,=notasMayores
                ldr     R3,=size
                ldr     R3,[R3]
                bl      notaMayor
; Resultado: notasMayores = 6,7,9,8
                end
; ==============================================================
; a) notaMayor (funcion no hoja: llama a mayor)
;   R4 = puntero notasPrimero, R5 = puntero notasSegundo
;   R2 = puntero notasMayores, R3 = elementos restantes
;   R0, R1 = parametros de mayor(a, b)
;   Se guardan R4, R5 (preservados) y LR (porque BL lo pisa).
; ==============================================================
notaMayor       stmfd   SP!,{R4,R5,LR}
                mov     R4,R0
                mov     R5,R1
lazo            cmp     R3,#0
                beq     salirNotaMayor
                ldr     R0,[R4],#4          ; a = notasPrimero[i]
                ldr     R1,[R5],#4          ; b = notasSegundo[i]
                stmfd   SP!,{R2,R3}         ; R2 y R3 no son preservados por mayor:
                bl      mayor               ; los guarda el llamador
                ldmfd   SP!,{R2,R3}
                str     R0,[R2],#4          ; notasMayores[i] = mayor(a, b)
                sub     R3,R3,#1
                b       lazo
salirNotaMayor  ldmfd   SP!,{R4,R5,LR}
                mov     PC,LR
; ==============================================================
; c) mayor (funcion hoja): R0 = a, R1 = b -> R0 = mayor
; ==============================================================
mayor           cmp     R0,R1
                movlt   R0,R1
                mov     PC,LR
; ==============================================================
