# Cómo usar estas fuentes en NotebookLM

Material para practicar el **segundo parcial práctico de Técnicas Digitales II** (UTN-FRC, 2026).

## Qué hay en la carpeta

| Archivo | Contenido |
|---|---|
| `td2_resumen_parcial_2do_practico_arm_assembler.md` | ARM en VisUAL: condiciones, direccionamiento, convención, stack y los ejercicios del TP6 resueltos |
| `td2_resumen_parcial_2do_practico_alu_verilog_registros.md` | ALU por etapas, banderas, shifter, SystemVerilog, transferencia de registros y los parciales 2024 y 2025 resueltos |
| `td2_resumen_parcial_2do_practico_adc.md` | Fórmulas de ADC, ejemplos y ejercicios del TP7, preguntas del cuestionario |

Los PDF para subir junto con estos `.md` están en sus carpetas de origen (no se duplican acá):

| Archivo | Contenido |
|---|---|
| `practico/tps/tp5/td2_consigna_tp5.pdf` | Consigna del TP5 (unidad procesadora, ALU, shifter, registros) |
| `practico/tps/tp6/td2_consigna_tp6.pdf` | Consigna del TP6 (assembler de ARM) con soluciones de la cátedra |
| `practico/tps/tp7/td2_consigna_tp7.pdf` | Consigna del TP7 (ADC) con los ejemplos resueltos |
| `parciales/parcial_2/td2_guia_cuestionario_repaso_parcial_2do_1.pdf` y `_2.pdf` | Cuestionarios de repaso de la UV con las respuestas correctas |

## Alcance del parcial (lo que dijo la profe)

- **ALU:** los módulos de la ALU en Verilog o en diagrama de bloques.
- **Assembler:** sin funciones recursivas ni funciones no hoja. Entran funciones hoja y programas sin funciones.
- **ADC:** los primeros ejercicios del TP7.

## Pedidos para pegar en el chat de NotebookLM

**Cuestionario corto**

> Haceme 5 preguntas de opción múltiple sobre condiciones y modos de direccionamiento de ARM, una por vez. Esperá mi respuesta antes de corregir y explicame el error.

**Ejercicio tipo parcial de ALU**

> Inventá una tabla de funciones nueva parecida a la del parcial 2024 (palabra A B D F H, con Cin en F0) y pedime: la etapa de la ALU, el shifter en SystemVerilog y los registros después de una palabra en hexadecimal. No me des la solución hasta que te mande la mía.

**Palabras de control**

> Dame 3 palabras de control en hexadecimal para la unidad procesadora del parcial 2024, con valores iniciales de R1, R2 y R3. Yo te digo los registros y las banderas, y vos me corregís paso por paso.

**Assembler**

> Dame un ejercicio de función hoja en ARM que recorra un vector o una cadena, con el código C como dato, como en el TP6. Corregí mi solución según la convención AAPCS y la regla de un solo return.

**Stack**

> Dame una función hoja que use ciertos registros y un valor de SP, y preguntame cómo queda el stack antes, durante y después del llamado.

**ADC**

> Inventá un problema de ADC con un sensor (sensibilidad, rango, resolución y Vref) y preguntame bits, ganancia, resolución del sistema y máximo medible, de a una cosa por vez.

**Errores típicos**

> Haceme preguntas que apunten a los errores que figuran en las secciones "Errores que cometí" de las fuentes.

## Cómo conviene usar las otras herramientas

- **Tarjetas didácticas:** para fórmulas de ADC, sufijos de condición, concatenaciones del shifter y reglas de la convención.
- **Cuestionario:** pedile que se enfoque en un tema por vez (ARM, ALU o ADC).
- **Resumen en audio:** para repasar las recetas en el colectivo sin mirar la pantalla.

## Convenciones que tiene que respetar al corregir

- Una sola instrucción `return` por función en C.
- Parámetros en R0 a R3, retorno en R0, R4 en adelante se guardan en el stack, LR solo si la función llama a otra.
- Stack full descending (`STMFD SP!` / `LDMFD SP!`).
- En SystemVerilog: `always_comb` con `=` para lógica combinacional, `always_ff` con `<=` para registros.
- Banderas: `Z = NOR` del resultado, `S` = bit más significativo, `C = C_N`, `V = C₍N−1₎ ⊕ C_N`, calculadas antes del shifter.
