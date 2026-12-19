; ==============================================================
; TP6 - Ejercicio 21 (VisUAL)
; a) Codigo maquina (hex) y b) modo de direccionamiento
;
; Dir.        Instruccion        Codigo      Direccionamiento
; 0x00000000  ldr R2,=L1         0xE59F201C  relativo al PC (literal pool)
; 0x00000004  ldr R0,[R2]        0xE5920000  indirecto por registro
; 0x00000008  ldr R1,[R2,#4]     0xE5921004  base + desplazamiento inmediato
; 0x0000000C  bl diff            0xEB000000  relativo al PC
; 0x00000010  end                (directiva, no genera codigo)
; 0x00000014  diff sub R0,R0,R1  0xE0400001  registro
; 0x00000018  mov PC,LR          0xE1A0F00E  registro
; 0x0000001C  L1 dcd 0xFF        0x000000FF  (dato)
; 0x00000020  L2 dcd 0xA         0x0000000A  (dato)
; 0x00000024  (literal pool)     0x0000001C  direccion de L1
;
; Detalle:
;  ldr R2,=L1 es una pseudo-instruccion: el ensamblador guarda la
;    direccion de L1 (0x1C) en un "literal pool" despues del codigo
;    (0x24) y la lee con ldr R2,[PC,#offset]:
;      offset = 0x24 - (0x00 + 8) = 0x1C  -> 0xE59F201C
;    (Como 0x1C entra en un inmediato, algunos ensambladores la
;     reemplazan por mov R2,#0x1C = 0xE3A0201C.)
;  Transferencia de memoria: cond | 01 | I | P | U | B | W | L | Rn | Rd | offset12
;    ldr R0,[R2]:    E | 01 | 0 | P=1 U=1 B=0 W=0 L=1 | Rn=2 | Rd=0 | 0x000 -> 0xE5920000
;    ldr R1,[R2,#4]: igual con Rd=1 y offset 0x004                    -> 0xE5921004
;  bl diff: cond AL | 101 | L=1 | offset = (0x14 - (0x0C + 8)) / 4 = 0  -> 0xEB000000
;  mov PC,LR: MOV con Rd=15 (PC) y Rm=14 (LR)                          -> 0xE1A0F00E
;
; Resultado: R0 = 0xFF - 0xA = 0xF5 (245)
; ==============================================================
                ldr     R2,=L1
                ldr     R0,[R2]
                ldr     R1,[R2,#4]
                bl      diff
                end
diff            sub     R0,R0,R1
                mov     PC,LR
L1              dcd     0xFF
L2              dcd     0xA
; ==============================================================
