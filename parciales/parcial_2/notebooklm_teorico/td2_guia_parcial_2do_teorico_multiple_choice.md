# Técnicas Digitales II: banco de opción múltiple para el parcial 2 teórico

Preguntas de opción múltiple sobre las clases 12 a 29 (de RTL a ADC). Cada una tiene una sola respuesta correcta, salvo que diga "marque todas las correctas". Después de cada pregunta está la respuesta y una justificación corta. Los temas marcados con ★ ya fueron tomados en parciales.

---

## Bloque 1: RTL, HDL y bloques constructivos

**1. ¿Qué es una microoperación? ★**
a) Una instrucción de assembler que tarda varios ciclos
b) Una operación elemental sobre registros que se realiza en un solo ciclo de reloj
c) Una subrutina del sistema operativo
d) Una instrucción de máquina de 32 bits
**Respuesta: b.** Se hace con datos de los registros, en un ciclo, y en general modifica o transfiere un registro.

**2. En RTL, ¿qué significa `T1: R2 ← R1`?**
a) R1 se copia en R2 en todos los ciclos
b) R2 se copia en R1 cuando T1 = 1
c) R1 se copia en R2 solo cuando la señal de control T1 vale 1
d) T1 se carga con la suma de R1 y R2
**Respuesta: c.** Lo que está antes de los dos puntos es la condición (señal de control).

**3. En un sumador-restador de 4 bits con señal X, ¿qué hace X = 1? ★**
a) Invierte A y pone Cin = 0
b) Invierte B con las XOR y pone C0 = 1, calculando A − B
c) Pone B en cero
d) Duplica el resultado
**Respuesta: b.** A − B = A + not(B) + 1 en complemento a 2.

**4. ¿Por qué los registros se construyen con flip-flops y no con latches?**
a) Los latches consumen más
b) El flip-flop captura solo en el flanco; con latches el dato atravesaría varios registros en un mismo nivel alto
c) Los latches no pueden guardar un bit
d) Los flip-flops no necesitan reloj
**Respuesta: b.**

**5. En SystemVerilog, dentro de `always_ff`, ¿qué asignación se usa?**
a) Bloqueante `=`
b) No bloqueante `<=`
c) `assign`
d) Cualquiera, da lo mismo
**Respuesta: b.** Con `<=` todos leen los valores viejos y se actualizan juntos, como flip-flops reales. Por eso `R1 <= R2; R2 <= R1;` intercambia.

**6. ¿Qué genera un `always_comb` al que le falta un `else`?**
a) Un error de compilación
b) Un latch no deseado
c) Un flip-flop con reset
d) Nada, se completa con ceros
**Respuesta: b.**

**7. ¿Qué fija la frecuencia máxima de un circuito síncrono?**
a) La cantidad de flip-flops
b) El camino crítico: Tc ≥ tpcq + tpd + tsetup
c) La tensión de alimentación únicamente
d) El tamaño de la memoria
**Respuesta: b.**

**8. En una FSM de Mealy, la salida depende de:**
a) Solo el estado
b) Solo las entradas
c) El estado y las entradas
d) El reloj
**Respuesta: c.** En Moore depende solo del estado.

**9. ¿Qué bandera indica desborde en una operación sin signo? ★**
a) N
b) Z
c) C
d) V
**Respuesta: c.**

**10. ¿Cómo se calcula V en una ALU de N bits?**
a) V = bit más significativo del resultado
b) V = CN xor CN−1 (acarreo de salida xor acarreo que entra al último bit)
c) V = NOR de todos los bits
d) V = Cin
**Respuesta: b.**

**11. Una ALU de 8 bits suma 0010 1010 + 1101 1110. ¿Cuáles son las banderas? ★**
a) N=1, Z=0, C=0, V=1
b) N=0, Z=0, C=1, V=0
c) N=0, Z=1, C=1, V=0
d) N=0, Z=0, C=1, V=1
**Respuesta: b.** Resultado 0000 1000 con acarreo 1. Los operandos tienen distinto signo (+42 y −34), así que no puede haber desborde con signo.

**12. 0111 + 0001 en 4 bits. ¿Qué pasa?**
a) C = 1, V = 0
b) C = 0, V = 1
c) Z = 1
d) No cambia ninguna bandera
**Respuesta: b.** 7 + 1 = 8 no entra en 4 bits con signo (da −8); sin signo está bien.

**13. Después de una resta A − B, C = 1 significa:**
a) Hubo préstamo, A < B sin signo
b) No hubo préstamo, A ≥ B sin signo
c) El resultado es negativo
d) Hubo desborde con signo
**Respuesta: b.** Trampa típica: en ARM el carry de la resta es "no préstamo".

**14. ¿Cuál es la función principal del archivo de registros en el datapath? ★**
a) Guardar el programa
b) Proveer los operandos a la ALU y guardar los resultados
c) Calcular la dirección del salto
d) Generar las señales de control
**Respuesta: b.**

**15. Un archivo de registros típico tiene: ★**
a) Un puerto de lectura y uno de escritura
b) Dos puertos de lectura combinacionales y uno de escritura síncrono
c) Tres puertos de escritura
d) Solo puertos de lectura
**Respuesta: b.** Para leer los dos operandos y escribir el resultado en el mismo ciclo.

**16. ¿Qué señal habilita la escritura en el archivo de registros?**
a) A1
b) RD2
c) WE3
d) A2
**Respuesta: c.** Se escribe WD3 en el registro A3 en el flanco de CLK si WE3 = 1.

**17. ¿Qué módulo se parece más al archivo de registros? ★**
a) La ALU
b) La memoria RAM, aunque es más grande, más lenta y de un solo puerto
c) El shifter
d) El extensor de signo
**Respuesta: b.**

**18. En la unidad procesadora de la clase, con palabra H F D B A, ¿qué indica D = 000?**
a) Se escribe en R0
b) No se escribe en ningún registro
c) Se usa la entrada externa
d) Se resetean los registros
**Respuesta: b.** En A y B, 000 selecciona la entrada externa.

**19. En la ALU de la clase (A + Y + Cin), ¿qué operación da Y = not(B) con Cin = 1?**
a) A + B
b) A − 1
c) A − B
d) A + 1
**Respuesta: c.**

**20. ¿Qué le falta a la unidad procesadora para ser una CPU?**
a) ALU
b) Archivo de registros
c) PC, memoria de programa, saltos y unidad de control
d) Shifter
**Respuesta: c.**

---

## Bloque 2: assembler ARM

**21. ¿Qué caracteriza a una arquitectura load-store? ★**
a) Las operaciones aritméticas pueden leer directamente de memoria
b) Solo LDR y STR acceden a memoria; las operaciones trabajan con registros o inmediatos
c) Solo algunos registros pueden acceder a memoria
d) No tiene registros
**Respuesta: b.**

**22. ¿Cuál de estas NO es una forma válida del segundo operando? ★**
a) Un registro
b) Un inmediato
c) Un registro desplazado por un inmediato
d) Una posición de memoria
**Respuesta: d.** ARM es load-store.

**23. ¿Qué corrimiento NO existe en ARM? ★**
a) LSL
b) ASR
c) ROL
d) RRX
**Respuesta: c.** ROL n es igual a ROR (32 − n). Tampoco existe ASL, porque es igual a LSL.

**24. ¿Por qué ARM no tiene ASL? ★**
a) Porque no se puede multiplicar con signo
b) Porque el corrimiento aritmético a la izquierda da los mismos bits que LSL
c) Porque lo reemplaza ROR
d) Porque las banderas no lo permiten
**Respuesta: b.**

**25. Dividir R1 por 8 cuando R1 es con signo: ★**
a) LSR R1, R1, #3
b) ASR R1, R1, #3
c) LSL R1, R1, #3
d) ROR R1, R1, #3
**Respuesta: b.** ASR conserva el signo.

**26. Rotar R1 cinco bits a la izquierda: ★**
a) ROL R1, R1, #5
b) ROR R1, R1, #5
c) ROR R1, R1, #27
d) LSL R1, R1, #5
**Respuesta: c.**

**27. 11110000 (−16 en 8 bits) con ASR 2 da:**
a) 00111100
b) 11111100
c) 11000000
d) 00001111
**Respuesta: b.** −4. Con LSR daría 00111100 (60).

**28. ¿Para qué sirve RSB?**
a) Restar sin banderas
b) Restar al revés (Op2 − Rn), porque el primer operando no puede ser inmediato
c) Rotar
d) Restar con carry
**Respuesta: b.** Ejemplo: R0 = 10 − R1 es RSB R0, R1, #10.

**29. ¿Qué hace CMP R0, R1?**
a) Copia R1 en R0
b) Resta R0 − R1, descarta el resultado y actualiza las banderas
c) Suma y guarda en R0
d) Compara y salta
**Respuesta: b.**

**30. ¿Qué banderas son exclusivas de los números con signo? ★**
a) C y Z
b) N y V
c) Solo Z
d) N y C
**Respuesta: b.** C es exclusiva de sin signo; Z sirve para ambos.

**31. Para comparar variables `unsigned`, ¿qué condiciones se usan?**
a) GT, GE, LT, LE
b) HI, HS, LO, LS
c) MI, PL
d) VS, VC
**Respuesta: b.**

**32. CMP R0, R1 con R0 = 0xFFFFFFFF y R1 = 1. ¿Qué es verdadero?**
a) GT verdadera y HS falsa
b) LT verdadera y HS verdadera
c) LT falsa y LO verdadera
d) EQ verdadera
**Respuesta: b.** Con signo −1 < 1; sin signo R0 es el mayor.

**33. Ejemplo de lectura errónea de una bandera: ★**
a) Usar C en una suma sin signo
b) Usar N para decidir si 0x80000000 sin signo es negativo
c) Usar Z para ver si dos números son iguales
d) Usar V en una suma con signo
**Respuesta: b.** Sin signo 0x80000000 es positivo aunque N = 1.

**34. Diferencia entre B y BL: ★**
a) BL salta más lejos
b) BL además guarda en LR la dirección de retorno
c) B guarda el PC en SP
d) Son iguales
**Respuesta: b.**

**35. ¿Qué es el pipeline? ★**
a) Un bus de datos
b) Una técnica en la que varias instrucciones se superponen en la ejecución, dividida en etapas
c) Una memoria cache
d) Una cola de interrupciones
**Respuesta: b.**

**36. En el pipeline de 3 etapas de ARM, un salto tomado: ★**
a) No afecta
b) Descarta las dos instrucciones ya buscadas y pierde 2 ciclos
c) Pierde 1 ciclo
d) Detiene la CPU hasta un reset
**Respuesta: b.** Se mitiga con ejecución condicional o predicción.

**37. ¿Por qué leer el PC en ARM da la dirección actual + 8?**
a) Porque las instrucciones son de 8 bytes
b) Por el pipeline: cuando se ejecuta una instrucción, el PC ya avanzó dos instrucciones
c) Por la alineación de memoria
d) Por el little-endian
**Respuesta: b.**

**38. LDR R0, [R1, #4]! es direccionamiento: ★**
a) Offset
b) Pre-indexado
c) Post-indexado
d) Inmediato
**Respuesta: b.** El ! actualiza la base antes de acceder.

**39. LDR R0, [R1], #4: ★**
a) Lee en R1 + 4 y R1 no cambia
b) Lee en R1 y después R1 = R1 + 4
c) Lee en R1 + 4 y R1 = R1 + 4
d) Escribe en R1
**Respuesta: b.** Post-indexado.

**40. Con R1 = 0x100 y R2 = 4, se ejecuta STR R0, [R1, R2]! y luego LDR R0, [R1], R2. ¿Cuánto vale R1 al final?**
a) 0x100
b) 0x104
c) 0x108
d) 0x10C
**Respuesta: c.** El primero deja 0x104; el segundo lee en 0x104 y deja 0x108.

**41. ¿Qué significa stack full descending? ★**
a) SP apunta al primer lugar libre y la pila crece hacia arriba
b) SP apunta al último dato guardado y la pila crece hacia direcciones menores
c) SP apunta al último dato y crece hacia arriba
d) La pila está llena
**Respuesta: b.**

**42. Para guardar R5, R7 y R8 solo con STR y aritméticas, la primera instrucción es: ★**
a) ADD SP, SP, #12
b) SUB SP, SP, #12
c) STR R5, [SP, #12]
d) MOV SP, #12
**Respuesta: b.** Después STR R5, [SP]; STR R7, [SP, #4]; STR R8, [SP, #8].

**43. ¿Qué instrucción recupera R5, R7 y R8 en un stack full descending? ★**
a) LDMFA SP!, {R5, R7, R8}
b) LDMFD SP!, {R5, R7, R8}
c) STMFD SP!, {R5, R7, R8}
d) LDR SP, {R5, R7, R8}
**Respuesta: b.** Equivale a LDMIA; el ! devuelve el SP a su valor original.

**44. ¿Qué registros son preservados en ARM?**
a) R0 a R3
b) R4 a R11, SP y LR
c) R12 y las banderas
d) Todos
**Respuesta: b.**

**45. "Los registros R0 a R3 deben ser guardados obligatoriamente por la función llamada antes de usarlos." ★**
a) Verdadero
b) Falso: son no preservados; si el que llama los necesita, los guarda él
**Respuesta: b.**

**46. "LR solo necesita guardarse si la subrutina llama a otra función." ★**
a) Verdadero
b) Falso
**Respuesta: a.** Solo un BL lo modifica.

**47. "El callee debe guardar siempre los registros que usa el caller, aunque no los modifique." ★**
a) Verdadero
b) Falso: solo guarda los preservados que efectivamente modifica
**Respuesta: b.**

**48. Una función nonleaf: ★**
a) No llama a otras funciones
b) Llama a otra función y por eso debe guardar LR
c) No puede usar el stack
d) Solo usa R0 a R3
**Respuesta: b.**

**49. Diferencia entre lenguaje máquina y ensamblador: ★**
a) Son lo mismo
b) Lenguaje máquina es binario y lo ejecuta el hardware; ensamblador es la versión con mnemónicos, traducida casi uno a uno
c) El ensamblador es un lenguaje de alto nivel
d) El lenguaje máquina no depende de la arquitectura
**Respuesta: b.**

**50. ¿Por qué #0x101 no es un inmediato válido en una instrucción de datos?**
a) Es negativo
b) No se puede formar rotando 8 bits una cantidad par de posiciones
c) Es mayor que 255 y no hay inmediatos mayores
d) Porque es impar
**Respuesta: b.** #0xFF0 sí es válido. 0x101 se carga con LDR R0, =0x101.

**51. ¿Qué campo distingue los formatos de datos, memoria y salto?**
a) cond
b) op (bits 27 y 26)
c) Rd
d) S
**Respuesta: b.**

---

## Bloque 3: microarquitectura

**52. Arquitectura vs. microarquitectura:**
a) Son sinónimos
b) Arquitectura es lo que ve el programador; microarquitectura es cómo está hecho el hardware
c) Microarquitectura es el set de instrucciones
d) Arquitectura es el layout del chip
**Respuesta: b.**

**53. ¿Qué instrucción fija el período del ciclo único?**
a) ADD
b) B
c) LDR
d) CMP
**Respuesta: c.** Usa las dos memorias, el archivo de registros y la ALU.

**54. Un BEQ se ejecuta con Z = 0. ¿Qué evita que salte? ★**
a) La ALU no calcula la dirección
b) La lógica condicional pone CondEx = 0, que anula PCSrc con una AND
c) La memoria de instrucciones se bloquea
d) Se resetea el PC
**Respuesta: b.** El PC toma PC + 4.

**55. Si CondEx = 0, ¿qué señales quedan en 0? ★ (marque todas las correctas)**
a) PCSrc
b) RegWrite
c) MemWrite
d) La escritura de banderas
**Respuesta: a, b, c y d.** La instrucción pasa por el datapath pero no escribe nada.

---

## Bloque 4: ADC y DAC

**56. ¿Para qué sirve el Sample & Hold? ★**
a) Para filtrar el aliasing
b) Para mantener constante la entrada del ADC durante la conversión
c) Para amplificar la señal
d) Para codificar en binario
**Respuesta: b.**

**57. Sin S&H, un ADC de 12 bits con conversión de 8 µs puede convertir senos de hasta aproximadamente:**
a) 1 MHz
b) 10 kHz
c) 9,7 Hz
d) 125 kHz
**Respuesta: c.** fmax = 1/(tc·π·2^N).

**58. SNR ideal de un ADC de 10 bits:**
a) 60 dB
b) Aproximadamente 62 dB
c) 80 dB
d) 98 dB
**Respuesta: b.** 6,02·10 + 1,76.

**59. ¿Dónde va el filtro antialiasing?**
a) Después del ADC
b) Antes del muestreo
c) Dentro del codificador
d) En el DAC
**Respuesta: b.** Después del muestreo el alias ya no se distingue.

**60. ¿Cuántas llaves tiene un DAC Kelvin de N bits? ★**
a) N
b) 2N
c) 2^N
d) N − 1
**Respuesta: c.**

**61. ¿Cuántas llaves tiene un DAC R-2R de N bits? ★**
a) N
b) 2N
c) 2^N
d) 2^N − 1
**Respuesta: a.** Y 2N resistencias.

**62. DAC R-2R de 4 bits en modo tensión, Vref = 5 V, código 1010: ★**
a) 2,5 V
b) 3,125 V
c) 1,25 V
d) 3,75 V
**Respuesta: b.** 5·10/16.

**63. Ventaja del R-2R en modo tensión: ★**
a) La ganancia es ajustable
b) La impedancia de salida es constante e independiente del código
c) Las llaves trabajan cerca de 0 V
d) Necesita 2^N resistencias
**Respuesta: b.** La ganancia ajustable y las llaves cerca de 0 V son del modo corriente.

**64. ¿Qué DAC es monotónico por construcción?**
a) R-2R
b) Kelvin
c) Sigma-delta
d) Ninguno
**Respuesta: b.**

**65. ¿Cuántos comparadores tiene un ADC flash de 8 bits?**
a) 8
b) 16
c) 255
d) 256
**Respuesta: c.** 2^N − 1.

**66. ¿Qué bloques tiene un ADC SAR? ★**
a) Integrador y contador
b) S&H, comparador, DAC interno y registro SAR con lógica de control
c) 2^N − 1 comparadores
d) Modulador de 1 bit y filtro digital
**Respuesta: b.**

**67. En el SAR, después de poner un bit en 1 de prueba: ★**
a) Si Vin ≥ VDAC el bit queda en 1; si no, vuelve a 0
b) Siempre queda en 1
c) Se reinicia la conversión
d) Se prueba el LSB
**Respuesta: a.**

**68. SAR de 6 bits con entrada 28. ¿Cuál es el registro después del paso 3? ★**
a) 011000
b) 010000
c) 011100
d) 100000
**Respuesta: a.** Paso 1: 32 no (000000). Paso 2: 16 sí (010000). Paso 3: 24 sí (011000).

**69. ¿Cuántas comparaciones hace un SAR de 12 bits?**
a) 1
b) 12
c) 4095
d) 4096
**Respuesta: b.** Una por bit, aunque el valor aparezca antes.

**70. ¿Por qué el ADC de doble rampa no depende de R y C?**
a) Porque no usa integrador
b) Porque la misma carga entra y sale con el mismo RC, que se cancela: Vin = Vref·tx/T
c) Porque usa un DAC
d) Porque es muy rápido
**Respuesta: b.**

**71. Ventaja del sobremuestreo: ★**
a) Baja el consumo
b) El ruido de cuantización se reparte en una banda más ancha y, filtrando, sube la SNR (cuadruplicar fs suma un bit)
c) Elimina la necesidad de referencia
d) Reduce la latencia
**Respuesta: b.**

**72. ¿Qué hay que agregar al ADC para que el sobremuestreo mejore la resolución? ★**
a) Un S&H más rápido
b) Un filtro digital pasa-bajos y un decimador
c) Un DAC de más bits
d) Un amplificador de ganancia 2
**Respuesta: b.** Sin filtrar, el ruido total sigue siendo el mismo.

**73. ¿Cuánto hay que sobremuestrear para ganar 2 bits sin noise shaping?**
a) k = 2
b) k = 4
c) k = 16
d) k = 64
**Respuesta: c.** k = 4^ΔN.

**74. Un sigma-delta de primer orden tiene: ★**
a) Dos integradores
b) Un integrador, un comparador y un DAC de 1 bit en lazo, seguidos de un filtro digital y decimador
c) 2^N comparadores
d) Un DAC R-2R y un registro SAR
**Respuesta: b.**

**75. ¿Qué hace el noise shaping del sigma-delta?**
a) Elimina la señal
b) Empuja el ruido de cuantización a frecuencias altas, donde lo elimina el filtro digital
c) Amplifica el ruido en baja frecuencia
d) Cambia la referencia
**Respuesta: b.**

**76. En un ADC pipeline, las etapas están separadas por: ★**
a) Registros SAR
b) Circuitos T/H (track & hold)
c) Filtros antialiasing
d) Comparadores
**Respuesta: b.**

**77. Característica del ADC pipeline: ★**
a) Baja latencia y baja velocidad
b) Una muestra por ciclo de reloj, con latencia de varios ciclos
c) Crece exponencialmente con los bits
d) No necesita DAC
**Respuesta: b.**

**78. ¿En qué aplicación es problemático un ADC pipeline? ★**
a) Video
b) Un lazo de control realimentado
c) Un osciloscopio
d) Comunicaciones
**Respuesta: b.** También en multiplexado de canales y disparo único.

**79. ¿Qué pasa en cada etapa de un pipeline o subrango?**
a) Se integra la entrada
b) Un ADC de pocos bits, un DAC, se resta y se amplifica el residuo
c) Se cuenta el tiempo de una rampa
d) Se sobremuestrea
**Respuesta: b.**

**80. Para la mayor resolución en señales lentas, ¿qué ADC conviene?**
a) Flash
b) Pipeline
c) Sigma-delta (o doble rampa)
d) SAR de 8 bits
**Respuesta: c.**

---

## Trampas frecuentes

- C en una resta significa "no hubo préstamo", no "desborde".
- Z sirve para números con y sin signo; N y V solo con signo; C solo sin signo.
- No existen ASL ni ROL en ARM: se usan LSL y ROR (32 − n).
- Pre-indexado lleva !, post-indexado tiene el desplazamiento fuera del corchete y offset no cambia la base.
- Full descending: el SP apunta al último dato guardado, no al primer lugar libre.
- R0 a R3 los guarda el caller (si los necesita); R4 a R11 los guarda el callee (si los modifica).
- Kelvin tiene 2^N llaves; R-2R tiene N llaves y 2N resistencias.
- El SAR siempre hace N comparaciones, aunque llegue antes al valor.
- La ganancia del sobremuestreo solo aparece si se agrega un filtro digital (y un decimador).
- El pipeline (de CPU o de ADC) mejora el rendimiento a cambio de latencia.
