# ARM assembler: ejercicios resueltos para el 2do parcial práctico de TD2

Técnicas Digitales II, UTN-FRC, 2026. Simulador: VisUAL.

## Alcance según la profe

- Entran programas sin funciones y **funciones hoja** (no llaman a otras funciones).
- **No entran** funciones recursivas ni funciones no hoja.
- La profe da el código C como dato. En la facultad se usa **un solo `return` por función**.

## Reglas que hay que saber

### Condiciones

| Sufijo | Significa | Tipo |
|---|---|---|
| `EQ` / `NE` | igual / distinto | cualquiera |
| `GT` / `GE` | mayor / mayor o igual | con signo |
| `LT` / `LE` | menor / menor o igual | con signo |
| `HI` / `HS` | mayor / mayor o igual | sin signo |
| `LO` / `LS` | menor / menor o igual | sin signo |

- La condición del `else` es la **opuesta exacta**: lo opuesto de `GE` es `LT`, lo opuesto de `GT` es `LE`.
- Para salir de un loop se salta con la condición **contraria** a la del `for` o `while`. Si el `for` es `i < n`, se sale con `BGE`.
- El salto de vuelta al principio del loop es **incondicional** (`B`).
- Cualquier instrucción puede llevar condición (`ADDGE`, `MOVLT`). Sin la `S` (`ADDS`, `SUBS`) la instrucción no actualiza las banderas.

### CMP, CMN y TST

- `CMP R0, R1` calcula `R0 − R1` solo para las banderas. Compara **números**.
- `CMN R0, R1` calcula `R0 + R1` solo para las banderas. Compara con el negativo: `R0` contra `−R1`.
- `TST R0, R1` calcula `R0 AND R1` solo para las banderas. Sirve para mirar **bits**. Ninguna de las tres guarda el resultado.

### MOV y LDR

- `MOV R0, #5` pone una constante o copia un registro. No toca la memoria.
- `LDR R0, =vect` carga la **dirección** de la etiqueta `vect`.
- `LDR R1, [R0]` lee la **memoria** en la dirección que hay en `R0`.
- `LDRB` y `STRB` leen y escriben **1 byte** (caracteres, `DCB`). `LDR` y `STR` usan **4 bytes** (words, `DCD`).

### Directivas

- `vect DCD 1,2,3` declara words (4 bytes cada uno).
- `cad DCB 'h','o','l','a',0` declara bytes. La cadena termina en 0.
- `vecB FILL 40` reserva 40 bytes, es decir, 10 words.

### Modos de direccionamiento

Con `R1 = 0x100` y `R2 = 0x4`, ejecutando en orden (cuestionario 2, pregunta 4):

| Instrucción | Modo | Dirección usada | ¿Cambia R1? | R1 después |
|---|---|---|---|---|
| `STR R0, [R1], R2` | post-indexado | 0x100 | sí | 0x104 |
| `STR R0, [R1, R2]` | offset | 0x108 | no | 0x104 |
| `LDR R0, [R1, R2]!` | pre-indexado | 0x108 | sí | 0x108 |

Otro orden (cuestionario 1, pregunta 4), con `R1 = 0x100` y `R2 = 0x4`:

| Instrucción | Modo | Dirección usada | ¿Cambia R1? | R1 después |
|---|---|---|---|---|
| `STR R0, [R1, R2]!` | pre-indexado | 0x104 | sí | 0x104 |
| `LDR R0, [R1], R2` | post-indexado | 0x104 | sí | 0x108 |
| `STR R0, [R1, R2]` | offset | 0x10C | no | 0x108 |

- **Post-indexado** `[R1], #4`: usa R1 y **después** le suma.
- **Pre-indexado** `[R1, #4]!`: suma **antes**, usa la suma y la guarda en R1. El `!` es lo que guarda.
- **Offset** `[R1, #4]`: usa R1 + 4 y R1 no cambia.
- **Escalado** `[R0, R3, LSL #2]`: dirección = R0 + R3·4. Sirve para leer `vec[i]` de words con `i` en R3.

### Convención de llamada (AAPCS)

- Parámetros en `R0`, `R1`, `R2`, `R3`. El valor de retorno va en `R0`.
- Si la función usa `R4` o más, los tiene que **guardar en el stack** al entrar y recuperar al salir. `R0` a `R3` y `R12` no se guardan.
- `LR` se guarda solo si la función hace `BL` adentro (no hoja). En una función hoja no se guarda.
- Se llama con `BL funcion` y se vuelve con `MOV PC, LR`.
- Stack full descending: `STMFD SP!, {R4, R5}` al entrar y `LDMFD SP!, {R4, R5}` al salir.
- Al apilar, el SP baja 4 bytes por registro. El registro de **número menor** queda en la **dirección menor**.

Ejemplo: `SP = 0xEEB00000` justo antes de llamar a una función que hace `STMFD SP!, {R4, R5, R6}`.

| Dirección | Contenido |
|---|---|
| 0xEEAFFFFC | R6 |
| 0xEEAFFFF8 | R5 |
| 0xEEAFFFF4 | R4 ← SP durante la función |

Antes de la llamada y después de volver, `SP = 0xEEB00000`.

### Qué registros se apilan (cuestionario 2, pregunta 7)

func1, func2 y func3 son no hoja; func4 es hoja.

| Función | Usa | Bloque de stack | Palabras |
|---|---|---|---|
| func1 | R5–R9 | R5, R6, R7, R8, R9, LR | 6 |
| func2 | R0–R4 | R4, LR | 2 |
| func3 | R3, R10–R12 | R10, R11, LR | 3 |
| func4 (hoja) | R11 | R11 | 1 |

Razonamiento: R0–R3 y R12 no se preservan. LR solo se guarda si la función llama a otra.

## Estructuras básicas

### if con OR (cuestionario, pregunta 1)

```c
if (R1 >= 145 || R2 > 45) { ... }
```

```text
        CMP  R1, #145
        BGE  SI
        CMP  R2, #45
        BGT  SI
        B    SALIR
SI      ...
```

Con OR, alcanza con que una se cumpla: se salta **al bloque** con la condición tal cual.

### if con AND (cuestionario, pregunta 2)

```c
if (val1 < 145 && val2 >= 45) { /* bloque SI */ }
```

```text
        CMP  R1, #145
        BGE  CONT        ; si falla la primera, no entra
        CMP  R2, #45
        BLT  CONT        ; si falla la segunda, no entra
SI      ...              ; bloque SI
CONT    ...
```

Con AND, alcanza con que una falle: se salta **afuera** con la condición opuesta.

### for (cuestionario, pregunta 3)

```c
int i = 0, suma = 0, n = 10;
for (i = 0; i < n; i++) suma = suma + 10;
```

```text
        MOV  R2, #0      ; i
        MOV  R3, #0      ; suma
        MOV  R1, #10     ; n
for     CMP  R2, R1
        BGE  salir
        ADD  R3, R3, #10
        ADD  R2, R2, #1
        B    for
salir   ...
```

### Recorrer dos vectores (cuestionario, pregunta 5)

```c
for (i = 0; i < 10; i++) vecB[i] = vecA[i] * 2;
```

```text
vecA    DCD  10,20,30,40,50,60,70,80,90,100
vecB    FILL 40
        MOV  R1, #0
        LDR  R2, =vecA
        LDR  R3, =vecB
for     CMP  R1, #10
        BGE  salir
        LDR  R0, [R2], #4
        MOV  R0, R0, LSL #1     ; por 2
        STR  R0, [R3], #4
        ADD  R1, R1, #1
        B    for
salir   ...
```

## TP6: ejercicios resueltos

### Ejercicio 1: if-else

R0 = g, R1 = h, con signo.

```c
if (g >= h) g = g + h; else g = g - h;     // parte 1
if (g < h)  h = h + 1; else h = h * 2;     // parte 2
```

Parte 1 con saltos:

```text
        CMP  R0, R1
        BLT  else
        ADD  R0, R0, R1
        B    fin
else    SUB  R0, R0, R1
fin
```

Parte 1 con ejecución condicional:

```text
        CMP   R0, R1
        ADDGE R0, R0, R1
        SUBLT R0, R0, R1
```

Parte 2 con saltos:

```text
        CMP  R0, R1
        BGE  else2
        ADD  R1, R1, #1
        B    fin2
else2   LSL  R1, R1, #1      ; h * 2
fin2
```

Parte 2 con ejecución condicional:

```text
        CMP   R0, R1
        ADDLT R1, R1, #1
        LSLGE R1, R1, #1
```

Densidad: la versión condicional usa menos instrucciones y no salta.

### Ejercicio 2: suma de 64 bits

`R2:R1 + R4:R3 → R6:R5` (parte alta : parte baja).

```text
        ADDS R5, R1, R3      ; partes bajas; la S guarda el carry
        ADC  R6, R2, R4      ; partes altas + carry
```

La `S` es obligatoria en `ADDS`: sin ella el carry de la parte baja se pierde.

### Ejercicio 3: probar un bit

Si el bit número R4 de R3 es 0, poner un 1 en el bit 16 de R6.

```text
        MOV  R0, #1
        LSL  R0, R0, R4          ; máscara: un 1 en la posición R4
        TST  R3, R0              ; R3 AND máscara, solo banderas
        BNE  salir               ; bit en 1: no hay alarma
        MOV  R0, #1
        ORR  R6, R6, R0, LSL #16 ; alarma: bit 16 en 1
salir
```

- La máscara hay que armarla porque el número de bit está en un registro.
- `ORR` pone bits en 1, `BIC` los pone en 0 y `EOR` los invierte.
- La solución del TP usa `AND` y `CMP #0`. `TST` hace lo mismo sin pisar R3.

### Ejercicio 4: switch

R0 = var, R1 = num.

```c
switch (var) {
    case 1: num = num * 2; break;
    case 2: num = num * 4; break;
    case 3: num = num * 8; break;
    default: num = -1;
}
```

```text
comp1   CMP  R0, #1
        BNE  comp2
        LSL  R1, R1, #1
        B    salir
comp2   CMP  R0, #2
        BNE  comp3
        LSL  R1, R1, #2
        B    salir
comp3   CMP  R0, #3
        BNE  default
        LSL  R1, R1, #3
        B    salir
default MOV  R1, #-1
salir
```

Ojo: la solución publicada del TP pone `mov R0,#-1` en el default. Tiene que ser R1, porque `num` está en R1.

### Ejercicio 5: while

R0 = num, R1 = count.

```c
num = 20; count = 0;
while (num > 1) { num = num / 2; count = count + 1; }
```

```text
        MOV  R0, #20
        MOV  R1, #0
loop    CMP  R0, #1
        BLE  salir           ; contraria de num > 1
        LSR  R0, R0, #1      ; num / 2
        ADD  R1, R1, #1
        B    loop
salir
```

### Ejercicio 6: sumar los primeros 100 naturales

```c
sum = 0;
for (i = 0; i < 100; i++) sum = sum + i;
```

```text
        MOV  R0, #0          ; i
        MOV  R1, #0          ; sum
loop    CMP  R0, #100
        BGE  salir
        ADD  R1, R1, R0
        ADD  R0, R0, #1
        B    loop
salir
```

Con `i < 100` suma de 0 a 99 y da 4950. Para 1 a 100 (5050) la condición tendría que ser `i <= 100`, con salida `BGT`.

### Ejercicio 7: copiar un vector

```text
array2  DCD  1,2,3,4,5,6,7,8,9,10
array1  FILL 40
        MOV  R0, #0
        LDR  R1, =array1
        LDR  R2, =array2
for     CMP  R0, #10
        BGE  salir
        LDR  R3, [R2], #4    ; post-indexado: lee y avanza
        STR  R3, [R1], #4
        ADD  R0, R0, #1
        B    for
salir
```

Sin post-indexado hay que avanzar a mano con `ADD R2, R2, #4` y `ADD R1, R1, #4`: dos instrucciones más por vuelta.

### Ejercicio 8: promedio de 8 words

El resultado se guarda en memoria justo después de VECT.

```text
        B    main
VECT    DCD  4,8,15,16,23,42,7,9
PROM    FILL 4
main    LDR  R0, =VECT
        MOV  R1, #0          ; i
        MOV  R2, #0          ; suma
for     CMP  R1, #8
        BGE  fin
        LDR  R3, [R0], #4
        ADD  R2, R2, R3
        ADD  R1, R1, #1
        B    for
fin     LSR  R2, R2, #3      ; dividir por 8 = correr 3 lugares (ASR si hay negativos)
        STR  R2, [R0]        ; R0 quedó apuntando justo después de VECT
        END
```

Suma 124, promedio 15 (división entera).

### Ejercicio 9: mayor de un vector, como función

`VECT = [1,3,6,7,12,34,5,76,2,0]`. Resultado: 76.

```c
int mayor(int vec[], int n) {
    int max = vec[0];
    int i;
    for (i = 0; i < n; i++)
        if (vec[i] > max) max = vec[i];
    return max;
}
```

```text
        B    main
vect    DCD  1,3,6,7,12,34,5,76,2,0
main    LDR  R0, =vect       ; parámetro 1: dirección
        MOV  R1, #10         ; parámetro 2: tamaño
        BL   mayor
        END

; R0 = &vec, R1 = n -> devuelve R0 = mayor
; R2 = i, R3 = max, R4 = vec[i]
mayor   STMFD SP!, {R4}
        MOV   R2, #0
        LDR   R3, [R0]
for     CMP   R2, R1
        BGE   salir
        LDR   R4, [R0], #4
        CMP   R3, R4
        MOVLT R3, R4         ; si max < vec[i], max = vec[i]
        ADD   R2, R2, #1
        B     for
salir   MOV   R0, R3         ; un solo retorno, en R0
        LDMFD SP!, {R4}
        MOV   PC, LR
```

### Ejercicio 11: pasar una cadena a mayúsculas

La cadena termina en 0 y solo tiene letras y espacios. `'a' − 'A' = 0x20`.

```c
void mayus(char cad[]) {
    int i = 0;
    while (cad[i] != 0) {
        if (cad[i] >= 'a') cad[i] = cad[i] - 0x20;
        i++;
    }
}
```

```text
        B    main
cad     DCB  'h','o','l','a',' ','M','u','n','d','o',0
main    LDR  R0, =cad
        BL   mayus
        END

; R0 = &cad, R1 = caracter
mayus
loop    LDRB  R1, [R0]
        CMP   R1, #0
        BEQ   fin            ; fin de la cadena
        CMP   R1, #0x61      ; 'a'
        SUBGE R1, R1, #0x20  ; minúscula -> mayúscula
        STRB  R1, [R0], #1   ; escribe y avanza 1 byte
        B     loop
fin     MOV   PC, LR
```

- No hace falta saber el largo: se recorre hasta el 0 final.
- Con caracteres se usa `LDRB` y `STRB`, y el puntero avanza de a 1.
- No usa R4 o más, así que no apila nada.

### Ejercicio 14: findNumber

Devuelve el índice de la primera aparición de `number`, o −1 si no está.

```c
int findNumber(int array[], int size, int number) {
    int i = 0;
    int indice = -1;
    while (i < size && indice == -1) {
        if (array[i] == number) indice = i;
        i++;
    }
    return indice;
}
```

```text
; R0 = &array, R1 = size, R2 = number -> devuelve R0 = índice o -1
; R3 = i, R4 = array[i]
findNumber
        STMFD SP!, {R4}
        MOV   R3, #0
for     CMP   R3, R1
        BGE   noEsta
        LDR   R4, [R0, R3, LSL #2]   ; array[i]: dirección + i*4
        CMP   R4, R2
        BEQ   salir                  ; encontrado: R3 ya es el índice
        ADD   R3, R3, #1
        B     for
noEsta  MOV   R3, #-1
salir   MOV   R0, R3                 ; un solo retorno
        LDMFD SP!, {R4}
        MOV   PC, LR
```

Programa que la usa:

```text
        B    main
array   DCD  4,1,3,5,36,89,53,68,966,43
size    DCD  10
main    LDR  R0, =array
        LDR  R1, =size
        LDR  R1, [R1]        ; el tamaño está en memoria: hay que leerlo
        MOV  R2, #5
        BL   findNumber      ; devuelve R0 = 3
        END
```

### Ejercicio 15: strcpy (función hoja con stack)

```c
void strcpy(char dst[], char src[]) {
    int i = 0;
    do { dst[i] = src[i]; } while (src[i++]);
}
```

```text
; R0 = &dst, R1 = &src, R4 = i, R2 = caracter
strcpy  STMFD SP!, {R4}
        MOV   R4, #0
loop    LDRB  R2, [R1, R4]
        STRB  R2, [R0, R4]
        ADD   R4, R4, #1
        CMP   R2, #0
        BNE   loop           ; copia también el 0 final
        LDMFD SP!, {R4}
        MOV   PC, LR
```

Stack con `SP = 0xBEFFF000` justo antes de la llamada:

| Momento | SP | Contenido |
|---|---|---|
| Antes | 0xBEFFF000 | — |
| Durante | 0xBEFFEFFC | R4 guardado en 0xBEFFEFFC |
| Después | 0xBEFFF000 | — |

### Función PROMEDIO (cuestionario, pregunta 6)

Recibe `R0 = &VEC1`, `R1 = &VEC2`, `R2 = &VEC3`, `R3 = N`. Guarda en VEC3 el promedio de cada estudiante y no retorna nada.

```text
        B     MAIN
VEC1    DCD   2,5,6,7,8,10,3,5,9,10
VEC2    DCD   9,6,7,8,5,6,8,9,3,10
VEC3    FILL  40
MAIN    LDR   R0, =VEC1
        LDR   R1, =VEC2
        LDR   R2, =VEC3
        MOV   R3, #10
        BL    PROMEDIO
        END

PROMEDIO
        STMFD SP!, {R4, R5, R6}
FOR     CMP   R3, #0
        BEQ   FIN
        LDR   R4, [R0], #4
        LDR   R5, [R1], #4
        ADD   R6, R4, R5
        LSR   R6, R6, #1     ; dividir por 2
        STR   R6, [R2], #4
        SUB   R3, R3, #1     ; usa N como contador hacia abajo
        B     FOR
FIN     LDMFD SP!, {R4, R5, R6}
        MOV   PC, LR
```

VEC3 queda `[5, 5, 6, 7, 6, 8, 5, 7, 6, 10]`.

### Función recorte (ejercicio de parcial)

`recorte(x, lim)`: devuelve `lim` si `x > lim`, `−lim` si `x < −lim`, y si no, `x`. R0 = x, R1 = lim.

```text
recorte CMP   R0, R1
        MOVGT R0, R1         ; x > lim -> lim
        CMN   R0, R1         ; compara x con -lim
        RSBLT R0, R1, #0     ; x < -lim -> 0 - lim
        MOV   PC, LR
```

- `CMN R0, R1` mira `R0 + R1`. Es negativo justo cuando `x < −lim`.
- `RSB R0, R1, #0` calcula `0 − R1`, o sea `−lim`.

## Errores que cometí al practicar

- Usar un mismo registro para dos cosas a la vez (por ejemplo, contador y dato).
- Confundir el índice `i` con la dirección del elemento.
- Olvidar el `END` del programa principal.
- Poner la condición de salida del loop al revés.
- Hacer condicional el salto de vuelta al principio del loop: tiene que ser `B`.
- No poner la `S` en `ADDS` cuando la instrucción siguiente necesita el carry.
