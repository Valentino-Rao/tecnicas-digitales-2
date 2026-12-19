; ==============================================================
; TP6 - Ejercicio 14 (VisUAL)
; a) Funcion en C:
;      int findNumber(int array[], int size, int number) {
;          int i;
;          for (i = 0; i < size; i++)
;              if (array[i] == number)
;                  return i;
;          return -1;
;      }
; b) Funcion en assembler (abajo, luego del END)
; c) Programa que busca un numero guardado en memoria en un vector
;    de 16 words tambien guardado en memoria.
; ==============================================================
; Datos en memoria
; ==============================================================
array           dcd     4,1,3,5,36,89,53,68,966,43,-7,12,0,25,-100,77
size            dcd     16
number          dcd     966                 ; numero a buscar
; ==============================================================
; c) Programa principal
;   R0 = direccion de array, R1 = size, R2 = numero a buscar
; ==============================================================
                ldr     R0,=array
                ldr     R1,=size
                ldr     R1,[R1]             ; R1 = 16
                ldr     R2,=number
                ldr     R2,[R2]             ; R2 = 966
                bl      findNumber
; Resultado: R0 = 8 (966 esta en array[8]); si no esta, R0 = -1
                end
; ==============================================================
; b) findNumber
;   R0 = direccion de array (al salir: indice o -1)
;   R1 = size, R2 = number, R3 = dato auxiliar, R4 = i
;   R4 es un registro preservado: se guarda en el stack.
; ==============================================================
findNumber      stmfd   SP!,{R4}
                mov     R4,#0               ; i = 0
otro            cmp     R4,R1               ; i < size ?
                mvneq   R0,#0               ; recorrio todo: R0 = -1
                beq     salir
                ldr     R3,[R0,R4,lsl #2]   ; dato = array[i] (i*4)
                cmp     R3,R2
                moveq   R0,R4               ; encontrado: R0 = i
                beq     salir
                add     R4,R4,#1            ; i++
                b       otro
salir           ldmfd   SP!,{R4}            ; recupera R4
                mov     PC,LR
; ==============================================================
