; ==============================================================
; TP6 - Ejercicio 15 (VisUAL)
; Funcion strcpy: copia la cadena src en dst.
;   void strcpy(char dst[], char src[]) {
;       int i = 0;
;       do {
;           dst[i] = src[i];
;       } while (src[i++]);
;   }
; a) R0 = dst, R1 = src, R4 = i, R2 = caracter auxiliar
;    R4 es preservado, se guarda en el stack. strcpy es una
;    funcion hoja (no llama a otra), asi que LR no se guarda.
;
; b) Estructura del stack (SP = 0xBEFFF000 antes del BL):
;
;    Antes del llamado:          Durante strcpy:            Luego del retorno:
;    Direccion   Dato            Direccion   Dato           Direccion   Dato
;    0xBEFFF000  ? <- SP         0xBEFFF000  ?              0xBEFFF000  ? <- SP
;                                0xBEFFEFFC  R4 <- SP       0xBEFFEFFC  R4 (queda el
;                                (R4 del llamador)                      valor, pero
;                                                                       fuera del stack)
;    STMFD SP!,{R4} decrementa SP en 4 y guarda R4 en 0xBEFFEFFC.
;    LDMFD SP!,{R4} recupera R4 y vuelve SP a 0xBEFFF000.
; ==============================================================
; Datos en memoria
; ==============================================================
src             dcb     0x54,0x44,0x32,0x20,0x55,0x54,0x4E,0   ; "TD2 UTN",0
dst             fill    8                                       ; espacio para la copia
; ==============================================================
; Programa principal
; ==============================================================
                ldr     R0,=dst
                ldr     R1,=src
                bl      strcpy
; Resultado: dst = "TD2 UTN",0
                end
; ==============================================================
; strcpy
; ==============================================================
strcpy          stmfd   SP!,{R4}            ; preserva R4
                mov     R4,#0               ; i = 0
copia           ldrb    R2,[R1,R4]          ; c = src[i]
                strb    R2,[R0,R4]          ; dst[i] = c
                add     R4,R4,#1            ; i++
                cmp     R2,#0               ; while (src[i] != 0)
                bne     copia
                ldmfd   SP!,{R4}            ; recupera R4
                mov     PC,LR
; ==============================================================
