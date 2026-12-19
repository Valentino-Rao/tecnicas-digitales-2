; ==============================================================
; TP6 - Ejercicio 11 (VisUAL)
; Pasa a mayusculas una cadena con terminacion nula guardada en
; VECT. Solo contiene letras ('a'-'z', 'A'-'Z') o espacios.
;   R0 = puntero a VECT, R1 = caracter.  'a' - 'A' = 0x20
; ==============================================================
; "Hola mundo",0  (se rellena con ceros hasta multiplo de 4 bytes)
VECT            dcb     0x48,0x6F,0x6C,0x61,0x20,0x6D,0x75,0x6E,0x64,0x6F,0,0
; ==============================================================
                ldr     R0,=VECT            ; direccion de la cadena
loop            ldrb    R1,[R0]             ; lee un caracter (1 byte)
                cmp     R1,#0               ; fin de cadena?
                beq     salir
                cmp     R1,#0x61            ; es minuscula? (>= 'a')
                subhs   R1,R1,#0x20         ; la convierte a mayuscula
                strbhs  R1,[R0]             ; y la escribe en la misma posicion
                add     R0,R0,#1            ; siguiente caracter
                b       loop
; Resultado: VECT = "HOLA MUNDO",0
salir           end
; ==============================================================
