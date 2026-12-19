; ==============================================================
; TP6 - Ejercicio 2 (VisUAL)
; Suma de dos numeros de 64 bits
;   num1 = R2:R1  (R2 parte alta, R1 parte baja)
;   num2 = R4:R3  (R4 parte alta, R3 parte baja)
;   res  = R6:R5  (R6 parte alta, R5 parte baja)
; ==============================================================
; Datos en memoria
; ==============================================================
NUM1L           dcd     0x1231AAAA          ; num1, parte baja
NUM1H           dcd     0xB3423433          ; num1, parte alta
NUM2L           dcd     0xFF232323          ; num2, parte baja
NUM2H           dcd     0x23323111          ; num2, parte alta
; ==============================================================
; Codigo
; ==============================================================
                ldr     R0,=NUM1L           ; direccion de num1 (parte baja)
                ldr     R1,[R0]
                ldr     R0,=NUM1H
                ldr     R2,[R0]
                ldr     R0,=NUM2L
                ldr     R3,[R0]
                ldr     R0,=NUM2H
                ldr     R4,[R0]
                adds    R5,R1,R3            ; suma partes bajas y actualiza C
                adc     R6,R2,R4            ; suma partes altas + acarreo
; Resultado: R6:R5 = 0xD6746545:0x1154CDCD
                end
; ==============================================================
