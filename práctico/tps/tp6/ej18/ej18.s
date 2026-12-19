; ==============================================================
; TP6 - Ejercicio 18 (VisUAL)
; Funcion aminuscula: pasa a minuscula todas las letras de una
; cadena con terminacion nula, salvo la primera letra de cada
; palabra, que pasa a mayuscula. Las palabras de menos de 3 letras
; quedan enteras en minuscula.
;   entrada: VECT = "El mUndo dE Hoy",0
;   salida:  VECT = "el Mundo de Hoy",0
; Parametro: R0 = direccion base de la cadena. Sin retorno.
; Funcion hoja que usa solo R0-R3 y R12: no necesita stack.
;   R0 = inicio de la palabra actual, R1 = puntero de busqueda
;   R2 = caracter, R3 = largo de la palabra, R12 = contador
; 'a' - 'A' = 0x20. Mayusculas: 0x41-0x5A, minusculas: 0x61-0x7A
; ==============================================================
; "El mUndo dE Hoy",0  (16 bytes)
VECT            dcb     0x45,0x6C,0x20,0x6D,0x55,0x6E,0x64,0x6F
                dcb     0x20,0x64,0x45,0x20,0x48,0x6F,0x79,0
; ==============================================================
                ldr     R0,=VECT
                bl      aminuscula
; Resultado: VECT = "el Mundo de Hoy",0
                end
; ==============================================================
aminuscula      ldrb    R2,[R0]             ; caracter actual (inicio de palabra)
                cmp     R2,#0               ; fin de cadena?
                beq     fin
                cmp     R2,#0x20            ; espacio?
                addeq   R0,R0,#1            ; lo saltea
                beq     aminuscula
; --- mide el largo de la palabra (hasta espacio o fin)
                mov     R1,R0
                mov     R3,#0
medir           ldrb    R2,[R1],#1
                cmp     R2,#0x20
                cmpne   R2,#0
                addne   R3,R3,#1            ; una letra mas
                bne     medir
; --- pasa toda la palabra a minuscula
                mov     R12,R3
minus           ldrb    R2,[R0]
                cmp     R2,#0x5A            ; es mayuscula? (<= 'Z')
                addls   R2,R2,#0x20         ; la pasa a minuscula
                strb    R2,[R0],#1
                subs    R12,R12,#1
                bne     minus
; --- si tiene 3 letras o mas, la primera va en mayuscula
                cmp     R3,#3
                blt     aminuscula          ; palabra corta: queda en minuscula
                sub     R1,R0,R3            ; direccion de la primera letra
                ldrb    R2,[R1]
                sub     R2,R2,#0x20         ; a mayuscula
                strb    R2,[R1]
                b       aminuscula          ; siguiente palabra
fin             mov     PC,LR
; ==============================================================
