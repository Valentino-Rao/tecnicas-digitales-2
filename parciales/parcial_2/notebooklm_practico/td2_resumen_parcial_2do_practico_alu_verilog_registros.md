# ALU, SystemVerilog y registros: ejercicios resueltos para el 2do parcial práctico de TD2

Técnicas Digitales II, UTN-FRC, 2026.

## Alcance según la profe

"Los módulos en Verilog de la ALU con su descripción en Verilog o el diagrama en bloque." Tipo de ejercicio que se repite:

1. Dada una unidad procesadora y su tabla de funciones, armar la **etapa de la ALU** con banderas (diagrama o SystemVerilog).
2. Describir la **unidad de corrimiento** en SystemVerilog.
3. Calcular el contenido de los **registros y banderas** después de aplicar una palabra de control en hexadecimal.

## Receta para leer la tabla de una ALU

1. Marcar dónde está `Cin` en la palabra de control y cuántos bits tiene cada campo.
2. Clasificar cada código como **aritmético** o **lógico**.
3. Toda operación aritmética se escribe como `A + Y + Cin`. Para cada fila, preguntarse cuánto vale `Y`: `0`, `B`, `B̄` o `1111`.
4. Sacar la expresión de `Y` y la señal que elige entre aritmética y lógica.
5. Dibujar o escribir los cinco bloques: generador de `Y`, sumador, unidad lógica, MUX final y banderas.

### Bloques

**Generador de Y:** un MUX o compuertas por bit. Ejemplos: `Yᵢ = F1·B̄ᵢ`, `Yᵢ = B̄ᵢ + F1`.

**Sumador completo, por bit:**

```text
Gᵢ    = Aᵢ ⊕ Yᵢ ⊕ Cᵢ
Cᵢ₊₁  = Aᵢ·Yᵢ + Cᵢ·(Aᵢ ⊕ Yᵢ)
C₀    = Cin
```

**Unidad lógica:** las compuertas de la tabla (AND, OR, XOR, NOT) y un MUX que elige.

**MUX final:** 0 = aritmética, 1 = lógica (o al revés, según la tabla).

**Banderas, con N bits:**

```text
Z = NOR(F₍N−1₎ ... F₀)     el resultado es cero
S = F₍N−1₎                 signo: bit más significativo
C = C_N                    carry de salida
V = C₍N−1₎ ⊕ C_N           desborde con signo
```

- Con 4 bits: `C = C4`, `V = C3 ⊕ C4`. Con 8 bits: `C = C8`, `V = C7 ⊕ C8`.
- `V = 1` cuando dos números del mismo signo dan un resultado del signo contrario.
- Opcional: anular C y V en las operaciones lógicas (`C = C_N · L̄`). El TP5 lo hace.
- Las banderas se calculan a la salida de la ALU, **antes** del shifter.

### SystemVerilog que hay que saber

- `always_comb` con `case` para MUX, ALU y shifter. Asignación con `=`.
- `always_ff @(posedge clk)` para registros. Asignación con `<=`.
- Poner `default` cuando el `case` no cubre todos los códigos, para no generar un latch.
- Operadores: `&` AND, `|` OR, `^` XOR, `~` NOT.
- `assign {Cout, G} = A + Y + Cin;` da la suma y el carry de salida juntos.
- Desborde sin carries internos: `V = (A[N-1] & Y[N-1] & ~G[N-1]) | (~A[N-1] & ~Y[N-1] & G[N-1])`.
- Una salida que se asigna dentro de `always_comb` se declara `output logic`.
- Dentro de `{ }` se separa con **coma**.
- Los nombres de los puertos son locales a cada módulo. `shifter u1(.F(resultado), ...)` conecta la entrada `F` del shifter al cable `resultado`.

## Receta del shifter

Con N bits y dato `D`:

| Operación | Concatenación | Qué pasa |
|---|---|---|
| SHL | `{D[N-2:0], 1'b0}` | corre a la izquierda, entra 0 abajo |
| SHR | `{1'b0, D[N-1:1]}` | corre a la derecha, entra 0 arriba |
| ASR | `{D[N-1], D[N-1:1]}` | corre a la derecha copiando el signo |
| ROL | `{D[N-2:0], D[N-1]}` | el bit de arriba pasa al final |
| ROR | `{D[0], D[N-1:1]}` | el bit de abajo pasa adelante |
| Cero | `'0` | salida en 0 |

Con 4 bits: ROL es `{F[2:0], F[3]}` y ROR es `{F[0], F[3:1]}`. Ejemplo: `0110` con ROR da `0011`.

## TP5: ALU de referencia (4 bits)

`F[3:0]`: `F[3]` elige lógica, `F[2:1] = S1 S0`, `F[0] = Cin`.

| F3 | S1 S0 | Cin = 0 | Cin = 1 |
|---|---|---|---|
| 0 | 00 | A | A + 1 |
| 0 | 01 | A + B | A + B + 1 |
| 0 | 10 | A + B̄ | A − B |
| 0 | 11 | A − 1 | A |
| 1 | 00 | A AND B | A AND B |
| 1 | 01 | A OR B | A OR B |
| 1 | 10 | A XOR B | A XOR B |
| 1 | 11 | NOT A | NOT A |

`Y`: `00 → 0`, `01 → B`, `10 → B̄`, `11 → 1111`.

```systemverilog
module alu(input  logic [3:0] A, B,
           input  logic [3:0] F,      // F[3]: tipo, F[2:1]: S, F[0]: Cin
           output logic [3:0] R,
           output logic [3:0] flags); // {V, S, Z, C}
    logic [3:0] Y, G, E;
    logic       Cout, Vout;

    always_comb
        case (F[2:1])
            2'b00: Y = 4'b0000;
            2'b01: Y = B;
            2'b10: Y = ~B;
            2'b11: Y = 4'b1111;
        endcase

    assign {Cout, G} = A + Y + F[0];

    always_comb
        case (F[2:1])
            2'b00: E = A & B;
            2'b01: E = A | B;
            2'b10: E = A ^ B;
            2'b11: E = ~A;
        endcase

    assign R     = F[3] ? E : G;
    assign Vout  = (A[3] & Y[3] & ~G[3]) | (~A[3] & ~Y[3] & G[3]);
    assign flags = {F[3] ? 1'b0 : Vout, R[3], R == 4'b0000, F[3] ? 1'b0 : Cout};
endmodule
```

## Cuestionario: ALU con control S1 S0 Cin (4 bits)

| S1 S0 | Cin = 0 | Cin = 1 |
|---|---|---|
| 00 | A + B | A AND B |
| 01 | A + B̄ | A OR B |
| 10 | A − 1 | A XOR B |
| 11 | A | NOT A |

**En qué fijarse:** acá `Cin` **no** es el carry del sumador. Elige entre aritmética (0) y lógica (1). El sumador trabaja con `C₀ = 0`.

| S1 S0 | Y | Da |
|---|---|---|
| 00 | B | A + B |
| 01 | B̄ | A + B̄ |
| 10 | 1111 | A − 1 |
| 11 | 0000 | A |

`Yᵢ = S̄1·(Bᵢ ⊕ S0) + S1·S̄0`.

```systemverilog
module alu(input  logic [3:0] A, B,
           input  logic       S1, S0, Cin,
           output logic [3:0] R);
    logic [3:0] Y, G, E;

    always_comb
        case ({S1, S0})
            2'b00: Y = B;
            2'b01: Y = ~B;
            2'b10: Y = 4'b1111;
            2'b11: Y = 4'b0000;
        endcase

    assign G = A + Y;            // C0 = 0

    always_comb
        case ({S1, S0})
            2'b00: E = A & B;
            2'b01: E = A | B;
            2'b10: E = A ^ B;
            2'b11: E = ~A;
        endcase

    assign R = Cin ? E : G;      // Cin elige el tipo
endmodule
```

## Parcial 4/7/2024, ejercicio 1

Unidad procesadora con archivo de registros R1 a R3, selección de bus A y bus B, ALU, unidad de corrimiento, banderas `V S Z C` con clock y realimentación de la salida del shifter a los registros.

Palabra de control de 11 bits (b10 a b0): `A(2) B(2) D(2) F(3) H(2)`. `F2 F1` es el código y `F0 = Cin`.

| código | A | B | D | F, Cin = 0 | F, Cin = 1 | H |
|---|---|---|---|---|---|---|
| 00 | entrada | entrada | ninguno | A + B̄ | A − B | S ← F |
| 01 | R1 | R1 | R1 | A − 1 | A | S ← ROL F |
| 10 | R2 | R2 | R2 | A ∨ B | — | S ← ROR F |
| 11 | R3 | R3 | R3 | Ā | — | S ← 0 |

Se pide:

- a) Contenido de los registros (de 4 bits) después de aplicar `0x4E6`, con R1 = 4, R2 = −6, R3 = 4. (10 puntos)
- b) Diagrama del hardware para ejecutar esa microoperación, con los circuitos de cada módulo. (25 puntos)
- c) Unidad de corrimiento en SystemVerilog. (15 puntos)

### Solución a

```text
0x4E6 en 11 bits = 100 1110 0110

 A    B    D    F     H
 10   01   11   001   10
 R2   R1   R3   A−B   ROR
```

Microoperación: `R3 ← ROR(R2 − R1)`. R2 = −6 = `1010`, R1 = 4 = `0100`.

```text
  1010     (A = −6)
+ 1011     (B̄)
+    1     (Cin)
------
1 0110     C4 = 1, C3 = 0
```

ROR de `0110` = `0011`.

| R1 | R2 | R3 | V | S | Z | C |
|---|---|---|---|---|---|---|
| 0x4 | 0xA | 0x3 | 1 | 0 | 0 | 1 |

- `V = 1`: −6 − 4 = −10 no entra en 4 bits con signo (rango −8 a 7).
- `S` y `Z` salen de `0110`, el resultado de la ALU, no del shifter.
- R1 y R2 no cambian.

### Solución b

**Aritmética.** `Y = B̄` con `F1 = 0` y `Y = 1111` con `F1 = 1`, así que `Yᵢ = B̄ᵢ + F1`. `C₀ = F0`. Cuatro sumadores completos encadenados hasta `C4`.

**Lógica.** OR de A y B, NOT de A. Un MUX 2:1 con `F1` elige: 0 = OR, 1 = NOT.

**MUX final.** `F2` elige: 0 = aritmética, 1 = lógica.

**Banderas.** `Z = NOR(F3..F0)`, `S = F3`, `C = C4`, `V = C3 ⊕ C4`, guardadas en flip-flops con CLK.

**Registros.** La salida `S` del shifter llega a R1, R2 y R3. Un decodificador 2 a 4 con `D1 D0` da la carga: `00` ninguno, `01` L1, `10` L2, `11` L3.

**Buses.** Bus A: MUX 4:1 con `A1 A0` (`00` entrada, `01` R1, `10` R2, `11` R3). Bus B: igual con `B1 B0`.

Para `0x4E6`: el bus A toma R2, el bus B toma R1, `Y = B̄`, `Cin = 1`, el MUX final elige la aritmética, el shifter hace ROR y el decodificador activa L3. En el flanco de clock, R3 carga el resultado.

```systemverilog
module alu(input  logic [3:0] A, B,
           input  logic [2:0] F,
           output logic [3:0] R,
           output logic       V, N, Z, C);
    logic [3:0] Y, G, E;
    logic       Cout;

    assign Y = F[1] ? 4'b1111 : ~B;
    assign {Cout, G} = A + Y + F[0];
    assign E = F[1] ? ~A : (A | B);
    assign R = F[2] ? E : G;

    assign V = (A[3] & Y[3] & ~G[3]) | (~A[3] & ~Y[3] & G[3]);
    assign N = R[3];             // bandera S de la figura
    assign Z = (R == 4'b0000);
    assign C = Cout;
endmodule

module registros(input  logic       clk,
                 input  logic [1:0] D,
                 input  logic [3:0] S,
                 output logic [3:0] R1, R2, R3);
    always_ff @(posedge clk)
        case (D)
            2'b01: R1 <= S;
            2'b10: R2 <= S;
            2'b11: R3 <= S;
        endcase                  // D = 00: no carga ninguno
endmodule
```

### Solución c

```systemverilog
module shifter(input  logic [3:0] F,
               input  logic [1:0] H,
               output logic [3:0] S);
    always_comb
        case (H)
            2'b00: S = F;
            2'b01: S = {F[2:0], F[3]};    // ROL
            2'b10: S = {F[0], F[3:1]};    // ROR
            2'b11: S = 4'b0;
        endcase
endmodule
```

### Errores que cometí en este parcial

- Hice el shifter de 8 bits cuando los registros son de 4.
- Separé con `;` dentro de `{ }`: va coma.
- Declaré la salida como `output` sin `logic`.
- Tenía ROL y ROR invertidos y con índices corridos.
- Escribí `end case`: es `endcase`.
- En el diagrama faltaban los registros, los buses, el shifter y las banderas.
- No dije que R1 y R2 no cambian ni calculé las banderas.

## Parcial 23/8/2025, ejercicio 1

Palabra de 11 bits (b10 a b0): `A(2) B(2) D(2) F(3) H(2)`. `F0 = Cin`. Registros de 8 bits.

| código | A | B | D | F, Cin = 0 | F, Cin = 1 | H |
|---|---|---|---|---|---|---|
| 00 | entrada | entrada | ninguno | A | A + 1 | S ← F |
| 01 | R1 | R1 | R1 | A + B̄ | A · B | S ← SHL F |
| 10 | R2 | R2 | R2 | A ∨ B | — | S ← ASR F |
| 11 | R3 | R3 | R3 | A ⊕ B | — | S ← 0 |

(En la foto, la barra de `B̄` en la fila 01 se ve borrosa. Se resolvió con `A + B̄`.)

Se pide: a) etapa de la ALU con banderas (25), b) unidad de corrimiento de 8 bits en SystemVerilog (15), c) registros y banderas después de `0x3A8` con R1 = 0x6F, R2 = 0x2B, R3 = 0xA6 (10).

### Clasificación

| F2 F1 F0 | Operación | Tipo |
|---|---|---|
| 000 | A | aritmética |
| 001 | A + 1 | aritmética |
| 010 | A + B̄ | aritmética |
| 011 | A · B | **lógica** |
| 10x | A ∨ B | lógica |
| 11x | A ⊕ B | lógica |

**La trampa:** `011` es lógica aunque `F2 = 0`. La selección no es solo `F2`:

```text
L = F2 + F1·F0
```

### Solución a

- `Yᵢ = F1·B̄ᵢ`, `C₀ = F0`. El `+1` de `A + 1` entra por el carry inicial.
- Unidad lógica: AND, OR y XOR, elegidas con `F2 F1` (`01` AND, `10` OR, `11` XOR).
- MUX final con `L`: 0 = aritmética, 1 = lógica.
- Banderas de 8 bits: `Z = NOR(F7..F0)`, `S = F7`, `C = C8 · L̄`, `V = (C7 ⊕ C8) · L̄`.

```systemverilog
module alu(input  logic [7:0] A, B,
           input  logic [2:0] F,
           output logic [7:0] R,
           output logic [3:0] flags);   // {V, S, Z, C}
    logic [7:0] Y, G, E;
    logic       Cout, Vout, L;

    assign Y = F[1] ? ~B : 8'b0;
    assign {Cout, G} = A + Y + F[0];

    always_comb
        case (F[2:1])
            2'b01:   E = A & B;
            2'b10:   E = A | B;
            2'b11:   E = A ^ B;
            default: E = 8'b0;
        endcase

    assign L = F[2] | (F[1] & F[0]);
    assign R = L ? E : G;

    assign Vout  = (A[7] & Y[7] & ~G[7]) | (~A[7] & ~Y[7] & G[7]);
    assign flags = {L ? 1'b0 : Vout, R[7], R == 8'b0, L ? 1'b0 : Cout};
endmodule
```

### Solución b

```systemverilog
module shifter(input  logic [7:0] F,
               input  logic [1:0] H,
               output logic [7:0] S);
    always_comb
        case (H)
            2'b00: S = F;
            2'b01: S = {F[6:0], 1'b0};    // SHL
            2'b10: S = {F[7], F[7:1]};    // ASR
            2'b11: S = 8'b0;
        endcase
endmodule
```

### Solución c

```text
0x3A8 = 011 1010 1000

 A    B    D    F     H
 01   11   01   010   00
 R1   R3   R1   A+B̄   S ← F
```

```text
B̄ = NOT 0xA6 = 0x59

  0110 1111   (0x6F)
+ 0101 1001   (0x59)
-----------
  1100 1000   (0xC8)    C7 = 1, C8 = 0
```

| R1 | R2 | R3 | V | S | Z | C |
|---|---|---|---|---|---|---|
| 0xC8 | 0x2B | 0xA6 | 1 | 1 | 0 | 0 |

`V = 1`: dos positivos dieron un resultado negativo. Si la fila fuera `A + B` (sin barra): R1 = 0x15, V = 0, S = 0, Z = 0, C = 1.

## Transferencia de registros (TP5)

### Cómo se lee

`T3: R1 ← R2, R2 ← R1`

| Símbolo | Significa |
|---|---|
| `T3:` | condición: solo pasa si `T3 = 1` |
| `←` | carga en el flanco de clock |
| `,` | las dos cosas pasan al mismo tiempo |

### Receta

1. Cada registro a la izquierda de `←` es un registro con carga.
2. Si un destino tiene una sola fuente, va directo. Si tiene varias, lleva un MUX.
3. La carga `L` es el OR de las `T` que escriben en ese registro.
4. Tabla de las `T` a las selecciones `S`.
5. Código: `always_ff`, `<=`, `if` con la condición.

### Ejercicio 1: intercambio

```systemverilog
module ej1 #(parameter int N = 8)(
    input  logic         clk, reset_n, T3,
    output logic [N-1:0] R1, R2
);
    always_ff @(posedge clk) begin
        if (!reset_n) begin
            R1 <= '0;
            R2 <= '0;
        end
        else if (T3) begin
            R1 <= R2;
            R2 <= R1;
        end
    end
endmodule
```

Tiene que ser `<=`: los dos registros usan los valores de antes del flanco y se intercambian sin auxiliar. Con `=` terminarían iguales.

### Ejercicio 2: cuatro fuentes, un destino

`T0: R5 ← R0`, `T1: R5 ← R1`, `T2: R5 ← R2`, `T3: R5 ← R3`. Solo una `T` vale 1 por vez.

| T3 T2 T1 T0 | S1 S0 | L |
|---|---|---|
| 0000 | xx | 0 |
| 0001 | 00 | 1 |
| 0010 | 01 | 1 |
| 0100 | 10 | 1 |
| 1000 | 11 | 1 |

```text
S1 = T2 + T3
S0 = T1 + T3
L  = T0 + T1 + T2 + T3
```

```systemverilog
module ej2(
    input  logic       clk, reset_n,
    input  logic       T0, T1, T2, T3,
    input  logic [3:0] R0, R1, R2, R3,
    output logic [3:0] R5
);
    logic [1:0] S;
    logic [3:0] D;
    logic       L;

    assign S[1] = T2 | T3;
    assign S[0] = T1 | T3;
    assign L    = T0 | T1 | T2 | T3;

    always_comb
        case (S)
            2'b00: D = R0;
            2'b01: D = R1;
            2'b10: D = R2;
            2'b11: D = R3;
        endcase

    always_ff @(posedge clk)
        if (!reset_n)  R5 <= '0;
        else if (L)    R5 <= D;
endmodule
```

### Ejercicio 8: microoperación a palabra de control

UP del TP5: palabra de 16 bits en orden `HHH FFFF DDD BBB AAA`. Código `000` en A o B = entrada externa; en D = no escribe.

Ejemplo: `R2 ← R1 + 1`.

| Campo | Valor | Por qué |
|---|---|---|
| H | 000 | transferencia |
| F | 0001 | A + 1 (F3 = 0, S = 00, Cin = 1) |
| D | 010 | R2 |
| B | 000 | no se usa |
| A | 001 | R1 |

`000 0001 010 000 001` = `0000 0010 1000 0001` = **0x0281**.

Truco: agrupar de a 4 bits desde la derecha para pasar a hexadecimal.
