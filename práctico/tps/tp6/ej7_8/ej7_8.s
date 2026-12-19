; ==============================================================
; TP6 - Ejercicios 7 y 8 (VisUAL), resueltos como funciones
;
; Programa principal:
;   1) copiar_a(array2, array1, 10)   -> Ej. 7 a) sin direccionamiento indexado
;   2) copiar_b(array2, array3, 10)   -> Ej. 7 b) con post-indexado
;   3) promedio(VECT, 8)              -> Ej. 8, guarda el promedio luego de VECT
;
; Convencion de llamada (AAPCS):
;   R0-R3 = parametros (no preservados), R0 = valor de retorno
;   R4-R11 = preservados (si se usan se guardan en el stack)
;   Las tres funciones son hoja y solo usan R0-R3 y R12, por eso
;   no necesitan guardar nada en el stack.
;
; Ej. 7 c) Densidad de codigo (instrucciones dentro del lazo):
;   a) cmp, bge, ldr, str, add, add, add, b = 8 por iteracion
;   b) cmp, bge, ldr, str, add, b           = 6 por iteracion
;   Con post-indexado se ahorran 2 instrucciones por elemento
;   (20 instrucciones menos ejecutadas para 10 elementos).
; ==============================================================
; Datos en memoria
; ==============================================================
array2          dcd     1,2,3,4,5,6,7,8,9,10    ; vector origen (10 words)
array1          fill    40                      ; destino Ej. 7 a) (10 words)
array3          fill    40                      ; destino Ej. 7 b) (10 words)
VECT            dcd     10,20,30,40,50,60,70,80 ; vector de 8 words (Ej. 8)
PROM            fill    4                       ; promedio, justo luego de VECT
; ==============================================================
; Programa principal
; ==============================================================
                ldr     R0,=array2          ; origen
                ldr     R1,=array1          ; destino
                mov     R2,#10              ; cantidad de elementos
                bl      copiar_a            ; Ej. 7 a)

                ldr     R0,=array2          ; origen
                ldr     R1,=array3          ; destino
                mov     R2,#10
                bl      copiar_b            ; Ej. 7 b)

                ldr     R0,=VECT            ; direccion base del vector
                mov     R1,#8               ; tamano del vector
                bl      promedio            ; Ej. 8, R0 = promedio
; Resultado: array1 = array3 = 1..10 ; PROM = R0 = 45 (0x2D)
                end
; ==============================================================
; copiar_a: copia un vector actualizando "a mano" las direcciones
;   R0 = direccion origen, R1 = direccion destino, R2 = n
;   R3 = i, R12 = dato auxiliar
; ==============================================================
copiar_a        mov     R3,#0               ; i = 0
lazo_a          cmp     R3,R2               ; i < n ?
                bge     fin_a
                ldr     R12,[R0]            ; dato = origen[i]
                str     R12,[R1]            ; destino[i] = dato
                add     R0,R0,#4            ; apunta al siguiente word de origen
                add     R1,R1,#4            ; apunta al siguiente word de destino
                add     R3,R3,#1            ; i++
                b       lazo_a
fin_a           mov     PC,LR               ; retorno
; ==============================================================
; copiar_b: misma copia usando direccionamiento post-indexado
;   R0 = direccion origen, R1 = direccion destino, R2 = n
;   R3 = i, R12 = dato auxiliar
; ==============================================================
copiar_b        mov     R3,#0               ; i = 0
lazo_b          cmp     R3,R2               ; i < n ?
                bge     fin_b
                ldr     R12,[R0],#4         ; dato = *origen; origen += 4
                str     R12,[R1],#4         ; *destino = dato; destino += 4
                add     R3,R3,#1            ; i++
                b       lazo_b
fin_b           mov     PC,LR               ; retorno
; ==============================================================
; promedio: promedio de un vector de 8 words con signo y lo guarda
; en la posicion de memoria siguiente al vector.
;   R0 = direccion de VECT (al salir: promedio), R1 = n (8)
;   R2 = suma, R3 = dato auxiliar
; VisUAL no tiene instruccion de division: como n = 8 = 2^3 el
; promedio se calcula con ASR #3 (division entera con signo).
; ==============================================================
promedio        mov     R2,#0               ; suma = 0
lazo_p          cmp     R1,#0               ; quedan elementos?
                beq     fin_p
                ldr     R3,[R0],#4          ; dato = VECT[i]; avanza el puntero
                add     R2,R2,R3            ; suma = suma + dato
                sub     R1,R1,#1
                b       lazo_p
fin_p           asr     R2,R2,#3            ; promedio = suma / 8
                str     R2,[R0]             ; R0 apunta justo luego de VECT
                mov     R0,R2               ; valor de retorno
                mov     PC,LR               ; retorno
; ==============================================================
