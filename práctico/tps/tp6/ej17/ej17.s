; ==============================================================
; TP6 - Ejercicio 17 (VisUAL)
; func1, func2 y func3 son no hoja; func4 es hoja.
;   func1 usa R4-R10
;   func2 usa R0-R5   (R0-R3 antes del llamado a func3)
;   func3 usa R3, R7-R9 (R3 antes del llamado a func4)
;   func4 usa R11-R12
;
; a) Palabras del bloque de stack de cada funcion
;   Regla (AAPCS): se guardan los registros preservados que la
;   funcion usa (R4-R11) y LR si la funcion llama a otra. R0-R3 y
;   R12 no se guardan (y R0-R3 / R3 solo se usan antes del llamado,
;   asi que tampoco los guarda el llamador).
;     func1: R4-R10 + LR = 8 palabras
;     func2: R4, R5 + LR = 3 palabras
;     func3: R7-R9  + LR = 4 palabras
;     func4: R11         = 1 palabra  (hoja: no guarda LR; R12 no se preserva)
;
; b) Stack luego del llamado a func4 (SP = 0xBFFFFF04 antes de func1)
;     Direccion     Dato
;     0xBFFFFF04    dato desconocido
;     0xBFFFFF00    LR (retorno al programa principal) -+
;     0xBFFFFEFC    R10                                 |
;     0xBFFFFEF8    R9                                  |
;     0xBFFFFEF4    R8                                  | bloque func1
;     0xBFFFFEF0    R7                                  | (8 palabras)
;     0xBFFFFEEC    R6                                  |
;     0xBFFFFEE8    R5                                  |
;     0xBFFFFEE4    R4                                 -+
;     0xBFFFFEE0    LR = 0x00091024 (retorno a func1)  -+
;     0xBFFFFEDC    R5                                  | bloque func2 (3)
;     0xBFFFFED8    R4                                 -+
;     0xBFFFFED4    LR = 0x00091180 (retorno a func2)  -+
;     0xBFFFFED0    R9                                  | bloque func3 (4)
;     0xBFFFFECC    R8                                  |
;     0xBFFFFEC8    R7                                 -+
;     0xBFFFFEC4    R11  <- SP                          ] bloque func4 (1)
;   STMFD guarda el registro de numero mas alto en la direccion mas
;   alta, por eso LR queda arriba de cada bloque.
;
; El programa de abajo reproduce las cuatro llamadas para ver el
; stack en VisUAL (poner un breakpoint en func4). Las direcciones
; de codigo, y por lo tanto los valores de LR, son las de este
; programa y no las 0x0009xxxx de la consigna.
; ==============================================================
                ldr     SP,=0xBFFFFF04      ; SP antes del llamado a func1
                bl      func1
; Resultado: SP vuelve a 0xBFFFFF04
                end
; ==============================================================
func1           stmfd   SP!,{R4-R10,LR}     ; 8 palabras
                bl      func2
                ldmfd   SP!,{R4-R10,LR}
                mov     PC,LR
; ==============================================================
func2           stmfd   SP!,{R4,R5,LR}      ; 3 palabras
                bl      func3
                ldmfd   SP!,{R4,R5,LR}
                mov     PC,LR
; ==============================================================
func3           stmfd   SP!,{R7-R9,LR}      ; 4 palabras
                bl      func4
                ldmfd   SP!,{R7-R9,LR}
                mov     PC,LR
; ==============================================================
func4           stmfd   SP!,{R11}           ; 1 palabra, SP = 0xBFFFFEC4
                ldmfd   SP!,{R11}
                mov     PC,LR
; ==============================================================
