; ==============================================================
; TP6 - Ejercicio 19 (VisUAL)
;   int func(int n, int k) {
;       int b;
;       b = k + 2;
;       if (n == 0) b = 10;
;       else        b = b + n + func(n - 1, k + 1);
;       return b;
;   }
; a) R0 = n (y valor de retorno), R1 = k, R4 = b, R5 = copia de n
;    func es recursiva (no hoja): guarda R4, R5 y LR.
;
; b) func(2,4):
;      func(0,6) = 10
;      func(1,5) = (5+2) + 1 + func(0,6) = 7 + 1 + 10  = 18
;      func(2,4) = (4+2) + 2 + func(1,5) = 6 + 2 + 18  = 26
;    Valor final: R0 = 26 = 0x1A
;
; c) Stack (SP = 0xBFF00100 antes del llamado). Cada llamado apila
;    3 palabras: STMFD SP!,{R4,R5,LR}. Las direcciones de retorno
;    son las de este programa: 0x10 (al principal) y 0x38 (dentro
;    de func, luego del BL recursivo).
;
;    Antes:  SP = 0xBFF00100
;
;    Durante (en el llamado mas profundo, func(0,6)):
;      Direccion     Dato
;      0xBFF00100    dato desconocido
;      0xBFF000FC    LR = 0x10           -+
;      0xBFF000F8    R5 (del principal)   | func(2,4)
;      0xBFF000F4    R4 (del principal)  -+
;      0xBFF000F0    LR = 0x38           -+
;      0xBFF000EC    R5 = 2               | func(1,5)
;      0xBFF000E8    R4 = 6              -+
;      0xBFF000E4    LR = 0x38           -+
;      0xBFF000E0    R5 = 1               | func(0,6)
;      0xBFF000DC    R4 = 7  <- SP       -+
;
;    Luego: cada LDMFD libera 3 palabras; al volver al principal
;    SP = 0xBFF00100 y R0 = 26 (los datos quedan escritos en
;    memoria, pero fuera del stack).
; ==============================================================
                ldr     SP,=0xBFF00100      ; 0x00
                mov     R0,#2               ; 0x04  n = 2
                mov     R1,#4               ; 0x08  k = 4
                bl      func                ; 0x0C
; Resultado: R0 = 26 (0x1A)
                end                         ; 0x10
; ==============================================================
func            stmfd   SP!,{R4,R5,LR}      ; 0x14
                add     R4,R1,#2            ; 0x18  b = k + 2
                cmp     R0,#0               ; 0x1C  n == 0 ?
                moveq   R4,#10              ; 0x20  b = 10
                beq     salir               ; 0x24
                mov     R5,R0               ; 0x28  guarda n
                sub     R0,R0,#1            ; 0x2C  n - 1
                add     R1,R1,#1            ; 0x30  k + 1
                bl      func                ; 0x34  R0 = func(n-1, k+1)
                add     R4,R4,R5            ; 0x38  b = b + n
                add     R4,R4,R0            ; 0x3C  b = b + func(...)
salir           mov     R0,R4               ; 0x40  return b
                ldmfd   SP!,{R4,R5,LR}      ; 0x44
                mov     PC,LR               ; 0x48
; ==============================================================
