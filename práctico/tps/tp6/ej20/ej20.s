; ==============================================================
; TP6 - Ejercicio 20 (VisUAL)
; a) Codigo maquina (hex) y b) modo de direccionamiento
;
; Dir.        Instruccion        Codigo      Direccionamiento
; 0x00000000  mov R0,#4          0xE3A00004  inmediato
; 0x00000004  mov R1,#5          0xE3A01005  inmediato
; 0x00000008  cmp R0,R1          0xE1500001  registro
; 0x0000000C  blt else           0xBA000001  relativo al PC
; 0x00000010  add R0,R0,R1       0xE0800001  registro
; 0x00000014  b salir            0xEA000000  relativo al PC
; 0x00000018  else sub R0,R0,R1  0xE0400001  registro
; 0x0000001C  salir end          (directiva, no genera codigo)
;
; Como se arma cada campo:
;  Procesamiento de datos: cond | 00 | I | opcode | S | Rn | Rd | Operand2
;    mov R0,#4:  E (AL) | 001 (I=1) | 1101 (MOV) | S=0 | Rn=0 | Rd=0 | imm=0x004
;                -> 1110 0011 1010 0000 0000 0000 0000 0100 = 0xE3A00004
;    cmp R0,R1:  E | 000 | 1010 (CMP) | S=1 | Rn=0 | Rd=0 | Rm=1 -> 0xE1500001
;    add R0,R0,R1: opcode 0100 (ADD) -> 0xE0800001
;    sub R0,R0,R1: opcode 0010 (SUB) -> 0xE0400001
;  Saltos: cond | 101 | L | offset de 24 bits = (destino - (PC + 8)) / 4
;    blt else:  cond LT = 1011, L=0, offset = (0x18 - 0x14) / 4 = 1
;               -> 0xBA000001
;    b salir:   cond AL = 1110, L=0, offset = (0x1C - 0x1C) / 4 = 0
;               -> 0xEA000000
;  (PC + 8 porque, por el pipeline, el PC ya apunta dos instrucciones
;   adelante cuando se ejecuta el salto.)
;
; Resultado: 4 < 5, se ejecuta el else -> R0 = 4 - 5 = -1
; ==============================================================
                mov     R0,#4
                mov     R1,#5
                cmp     R0,R1
                blt     else
                add     R0,R0,R1
                b       salir
else            sub     R0,R0,R1
salir           end
; ==============================================================
