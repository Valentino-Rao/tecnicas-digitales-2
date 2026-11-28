# Técnicas Digitales II: teoría para el parcial 2 teórico (clases 12 a 29)

UTN-FRC, 2026. Profesor: Dr. Ing. Steiner Guillermo. Bibliografía: Harris & Harris, *Digital Design and Computer Architecture: ARM Edition*, caps. 3 a 7; Morris Mano, *Ingeniería computacional*, cap. 7; Analog Devices, *The Data Conversion Handbook*, caps. 2 y 3.

Formato del parcial: 10 ítems de 10 puntos; se aprueba con 60. Las preguntas son conceptuales y se repiten de un año a otro. Temas que **no** entran: compilador, interrupciones, GPIO, RS-232, SPI e I2C.

Temas que más se repitieron (2018, 2019, 2024 y 2025): archivo de registros, stack full descending, ADC de aproximaciones sucesivas (SAR), DAC R-2R, ADC pipeline y banderas para números con y sin signo.

---

## Unidad 9: de los registros a la unidad procesadora

### Clase 12: sistemas secuenciales síncronos y RTL

- **Combinacional**: la salida depende solo de la entrada actual. **Secuencial**: depende también de la historia, porque tiene memoria (estado).
- **Latch D**: sensible al nivel; mientras el reloj está en 1 es transparente. **Flip-flop D**: sensible al flanco; copia D en Q solo en el instante del flanco, como sacar una foto. Los registros se hacen con flip-flops porque con latches el dato atravesaría varios registros durante un mismo nivel alto.
- **Registro**: N flip-flops con el mismo reloj. Con habilitación, un mux en la entrada elige entre el dato nuevo y el propio Q. Nunca se hace una AND con el reloj.
- **Circuito secuencial síncrono**: solo lógica combinacional y registros; todos los registros con el mismo reloj; todo lazo cerrado pasa por un registro.
- **RTL (Register-Transfer Level)**: describir el sistema como datos que viajan de un registro a otro y se transforman en la lógica del medio.
- **Velocidad máxima**: el período cumple Tc ≥ tpcq + tpd + tsetup. El camino combinacional más lento es el camino crítico.
- **Máquinas de estado (FSM)**: registro de estado, lógica de estado siguiente y lógica de salida. En Moore la salida depende solo del estado; en Mealy, del estado y de las entradas (reacciona antes, pero puede tener glitches).

### Clase 13: lenguaje de descripción de hardware (HDL)

- Un HDL no se ejecuta línea por línea: describe un circuito donde todo funciona en paralelo. Una herramienta lo sintetiza (lo pasa a compuertas y flip-flops) o lo simula. En la materia se usa SystemVerilog.
- Un módulo es una caja con entradas y salidas, como un integrado. Estilo comportamental (qué hace) o estructural (cómo se conecta).
- `assign` y `always_comb` describen lógica combinacional; `always_ff @(posedge clk)` describe flip-flops.
- **No bloqueante `<=`** (en `always_ff`): todos los lados derechos se leen con los valores viejos y los registros se actualizan juntos. **Bloqueante `=`** (en `always_comb`): cada línea ve el resultado de la anterior. Con `<=`, tres asignaciones encadenadas forman tres flip-flops; con `=` colapsan en uno. Por eso el intercambio `R1 <= R2; R2 <= R1;` funciona.
- **Latch accidental**: si en lógica combinacional falta un `else` o un `default`, se infiere un latch.

### Clase 14: bloques constructivos

**Sumadores**
- Half adder: S = A xor B, Cout = A·B. Full adder: S = A xor B xor Cin, Cout = A·B + Cin·(A xor B).
- Ripple carry: N full adders en cadena; cada uno espera el acarreo del anterior. Carry lookahead: calcula por adelantado si cada bloque genera (G = A·B) o propaga (P = A + B) el acarreo. Prefijo: todos los acarreos en log2 N niveles.
- Resta en complemento a 2: A − B = A + not(B) + 1.
- **Sumador-restador de 4 bits**: 4 full adders en cascada y una XOR en cada bit de B, todas controladas por la señal X, que además entra como acarreo inicial C0. Con X = 0 la XOR deja pasar B y C0 = 0: suma. Con X = 1 la XOR invierte B y C0 = 1: resta.

**Banderas**
- **N** (negativo): bit más significativo del resultado. Solo significa "negativo" si el número tiene signo.
- **Z** (cero): 1 si todos los bits del resultado son 0 (NOR de todos los bits). Sirve para los dos tipos de números.
- **C** (carry): acarreo de salida del último bit; desborde sin signo. En una resta, C = 1 significa que no hubo préstamo, o sea A ≥ B sin signo.
- **V** (overflow): desborde con signo; dos operandos del mismo signo dan un resultado de signo contrario. V = CN xor CN−1 (los dos últimos acarreos son distintos).
- Ejemplos con 4 bits: 0111 + 0001 = 1000 da N=1, V=1 (7+1 desborda con signo). 1111 + 0001 = 0000 da Z=1, C=1 (15+1 desborda sin signo; con signo −1+1 = 0 está bien). 0011 − 0101 = 1110 da N=1, C=0 (hubo préstamo).

**ALU y desplazadores**
- La ALU tiene un sumador-restador y compuertas lógicas en paralelo; un mux final elige qué resultado sale según el código de operación.
- LSL: izquierda, entran ceros, multiplica por 2^n. LSR: derecha, entran ceros, divide sin signo. ASR: derecha copiando el bit de signo, divide con signo. ROR y ROL: lo que sale por un lado entra por el otro. El barrel shifter desplaza cualquier cantidad en un solo ciclo.

**Memorias y archivo de registros**
- Una memoria es una tabla de 2^N palabras de M bits. La dirección activa una fila (wordline) y los datos viajan por las columnas (bitlines). DRAM: 1 transistor y 1 capacitor, densa, hay que refrescarla. SRAM: dos inversores cruzados, rápida (caches). Flip-flops: los más rápidos (registros). ROM: no volátil.
- **Archivo de registros**: módulo del procesador que agrupa los registros de propósito general y permite accederlos por número (dirección). Es una memoria pequeña, rápida y multipuerto: dos puertos de lectura combinacionales (para leer los dos operandos a la vez) y uno de escritura síncrono.
- Entradas: A1 y A2 (direcciones a leer, 4 bits en ARM), A3 (dirección a escribir), WD3 (dato a escribir, 32 bits), WE3 (habilitación de escritura) y CLK. Salidas: RD1 y RD2 (32 bits). Por dentro: un decodificador de A3 habilita la escritura de un solo registro, y dos multiplexores comandados por A1 y A2 eligen qué registro sale por cada puerto.

### Clase 15: unidad procesadora, microoperaciones y RTL

- La unidad procesadora es un datapath: archivo de registros R1 a R7, dos mux (A y B), ALU con banderas V, S, Z y C, y un shifter. El resultado vuelve al archivo de registros. No hay unidad de control: se le da, ciclo a ciclo, una **palabra de control** de 16 bits: H[15:13] F[12:9] D[8:6] B[5:3] A[2:0].
- A y B eligen los registros fuente (000 = entrada externa), D el destino (000 = no se escribe), F la operación de la ALU y H la del shifter.
- La ALU saca todas las operaciones aritméticas de un solo sumador: A + Y + Cin, con Y igual a 0, B, not(B) o todos unos. Con Y = 0: transferencia (Cin=0) o incremento (Cin=1). Con Y = B: suma. Con Y = not(B) y Cin = 1: resta. Con Y = todos unos y Cin = 0: decremento.
- **Microoperación**: operación elemental que la unidad procesadora realiza en un solo ciclo de reloj. Se hace con la información guardada en los registros y en general modifica el valor de un registro o lo transfiere a otro.
- **RTL (Register Transfer Language)**: lenguaje simbólico para describir el flujo de datos entre registros. Transferencia: R2 ← R1. Condicionada por una señal de control: T1: R2 ← R1 (solo si T1 = 1). Sumador-restador: X'T1: R1 ← R1 + R2 y XT1: R1 ← R1 + R2' + 1.
- Grupos de microoperaciones: transferencia, aritméticas, lógicas y de corrimiento.
- **Señal de control**: bit que le dice al datapath qué hacer en un ciclo: selecciona la entrada de un mux, habilita una escritura o elige la operación de la ALU o del shifter.
- Ejemplo: R1 ← R2 − R3 es A = 010, B = 011, F = 0101, H = 000, D = 001: palabra 000 0101 001 011 010.
- A la unidad procesadora le faltan PC, memoria de programa, saltos y unidad de control para ser una CPU.

---

## Unidad 10: assembler y microarquitectura ARM

### Clase 16: registros, operandos y memoria

- ARM es una arquitectura **load-store** (RISC): las operaciones aritméticas y lógicas trabajan solo con registros o inmediatos, y a la memoria se accede únicamente con LDR (carga) y STR (almacenamiento). Para hacer a = b + c con variables en memoria: LDR, LDR, ADD, STR. En una arquitectura que no es load-store (x86) existe ADD [mem], reg.
- Principios de diseño: la regularidad simplifica; hacer rápido lo común; lo pequeño es rápido; un buen diseño exige compromisos.
- 16 registros de 32 bits: R0 a R12 de uso general, R13 = SP, R14 = LR, R15 = PC.
- Memoria direccionable por byte; word de 4 bytes alineada; little-endian (el byte menos significativo en la dirección más baja).

### Clase 17: instrucciones de procesamiento de datos

- Niveles de lenguaje: alto (abstracción del hardware), medio (abstracción pero con acceso a bajo nivel, como punteros en C) y bajo (dependiente de la arquitectura).
- Forma: OP Rd, Rn, Op2. El primer operando siempre es un registro. El segundo (Op2) puede ser: un registro (ADD R2, R1, R3); un inmediato (ADD R2, R1, #0x20); un registro desplazado un inmediato (ADD R2, R1, R3, LSL #2, que es R1 + 4·R3); o un registro desplazado lo que indica otro registro (ADD R2, R1, R3, LSL R4).
- Lógicas: AND, ORR, EOR, BIC (borra bits), MVN (NOT). Aritméticas: ADD, SUB, RSB (resta inversa, existe porque Op1 no puede ser inmediato), ADC, SBC, RSC. Comparación: CMP, CMN, TST, TEQ; operan, descartan el resultado y solo cambian las banderas. El sufijo S hace que una instrucción actualice las banderas.
- **Corrimientos**: no son instrucciones propias sino modificadores del Op2 (LSL R2, R1, #3 es MOV R2, R1, LSL #3). Hay cinco: LSL, LSR, ASR, ROR y RRX (rotación de 1 bit a través del carry).
- Lógico vs. aritmético: el lógico siempre llena con ceros; el aritmético conserva el signo. Con 8 bits, 11110000 (−16) con LSR 2 da 00111100 (60, mal) y con ASR 2 da 11111100 (−4, bien).
- No hay ASL porque daría los mismos bits que LSL. No hay ROL porque rotar n a la izquierda es rotar 32 − n a la derecha: ROL #20 = ROR #12.
- Equivalencias: dividir por 4 sin signo = LSR #2; dividir por 8 con signo = ASR #3; multiplicar por 4 = LSL #2; rotar 5 a la izquierda = ROR #27. ASR redondea hacia menos infinito (−7 ASR 1 = −4).

### Clase 18: banderas y ejecución condicional

- Primero una instrucción mide (deja NZCV) y después las siguientes preguntan con un sufijo de condición. Si la condición es falsa, la instrucción no tiene efecto.
- **N y V se usan solo en comparaciones con signo; C solo en comparaciones sin signo; Z en ambas.**
- Sin signo: HI (>, C=1 y Z=0), HS (≥, C=1), LO (<, C=0), LS (≤, C=0 o Z=1). Con signo: GT (>, Z=0 y N=V), GE (≥, N=V), LT (<, N≠V), LE (≤, Z=1 o N≠V). Ambos: EQ (Z=1), NE (Z=0). Otras: MI/PL, VS/VC, AL.
- Ejemplo: CMP R0, R1 con R0 = 0xFFFFFFFF y R1 = 1 da N=1, Z=0, C=1, V=0. Con signo R0 = −1 y LT es verdadera; sin signo R0 es enorme y HS es verdadera. Por eso int usa GT/GE/LT/LE y unsigned usa HI/HS/LO/LS.
- Lecturas erróneas: N con sin signo (0x80000000 tiene N=1 pero es positivo); C con signo (−1 + 1 da C=1 aunque el resultado 0 es correcto); V con sin signo (0x7FFFFFFF + 1 da V=1 aunque 2^31 es correcto).

### Clase 19: bifurcaciones y pipeline

- **B** carga el PC con la dirección destino (salto relativo). **BL** además guarda en LR la dirección de la instrucción siguiente para poder volver con MOV PC, LR: se usa para llamar funciones. En lenguaje máquina se distinguen por el bit L.
- Regla: si el salto está al principio de un bloque (para saltearlo) se usa la condición inversa; si está al final (para repetir), la condición tal cual.
- **Pipeline**: técnica en la que varias instrucciones se superponen en la ejecución, paralelizando sus etapas, como una línea de montaje (lavar, secar y guardar platos). ARM clásico: búsqueda, decodificación y ejecución. Leer el PC da la dirección actual + 8.
- **Efecto en un salto**: se resuelve en la etapa de ejecución; las dos instrucciones siguientes ya buscadas y decodificadas se descartan y se pierden 2 ciclos. Soluciones: ejecución condicional (ADDGE, SUBLT) en bloques cortos, que no vacía el pipeline, o predicción de saltos.

### Clase 20: acceso a memoria y modos de direccionamiento

- Offset: LDR R0, [R1, #4] lee en R1 + 4 y R1 no cambia (también con registro, [R1, R2], o registro escalado, [R1, R2, LSL #2]).
- Pre-indexado: LDR R0, [R1, #4]! calcula R1 + 4, accede ahí y deja R1 actualizado.
- Post-indexado: LDR R0, [R1], #4 accede en R1 y después le suma 4.
- Truco: si el desplazamiento está dentro del corchete se usa para la dirección; el signo ! significa "y guardalo en la base"; si está afuera, primero se accede y después se suma.
- Ejemplo secuencial con R1 = 0x100 y R2 = 4: STR R0, [R1, R2]! escribe en 0x104 y R1 queda 0x104; LDR R0, [R1], R2 lee en 0x104 y R1 queda 0x108; STR R0, [R1, R2] escribe en 0x10C y R1 sigue en 0x108.
- Tamaños: LDR/STR word, LDRH media palabra, LDRB byte; LDRSB y LDRSH extienden el signo.

### Clase 21: funciones y stack

- Llamar: argumentos en R0 a R3, BL funcion. Volver: resultado en R0, MOV PC, LR.
- **Preservados**: R4 a R11, SP y LR. Si la función los modifica, debe guardarlos antes y restaurarlos antes de salir.
- **No preservados**: R0 a R3, R12 y las banderas. La función los usa libremente; si el que llama los necesita, los guarda él.
- **Leaf** (hoja): no llama a otra función. **Nonleaf**: llama a otra y por eso tiene que guardar LR, porque su BL lo pisaría. Una recursiva es nonleaf.
- **Stack full descending**: SP apunta al último dato guardado (full) y la pila crece hacia direcciones menores (descending). Para guardar, primero se baja el SP y después se escribe.
- Guardar R5, R7 y R8 con STR: SUB SP, SP, #12; STR R5, [SP]; STR R7, [SP, #4]; STR R8, [SP, #8]. Recuperar con una instrucción: LDMFD SP!, {R5, R7, R8} (equivale a LDMIA). El registro de número menor queda en la dirección más baja. Con SP inicial 0x1000, durante la función SP = 0x0FF4, con R5 en 0x0FF4, R7 en 0x0FF8 y R8 en 0x0FFC.
- Variante con pre-indexado: STR R8, [SP, #-4]!, luego R7, luego R5.
- Nonleaf típica: STMFD SP!, {R4, LR} al entrar y LDMFD SP!, {R4, PC} al salir.

### Clase 22: lenguaje máquina

- **Lenguaje máquina**: representación binaria de las instrucciones, lo único que el hardware ejecuta; en ARM, 32 bits por instrucción divididos en campos. **Ensamblador**: las mismas instrucciones con mnemónicos para que las lea una persona; un programa ensamblador las traduce, casi uno a uno (salvo directivas, etiquetas y pseudo-instrucciones como LDR R0, =0x101).
- Formatos: datos (op = 00: cond, I, cmd, S, Rn, Rd, Src2), memoria (op = 01: cond, I, P, U, B, W, L, Rn, Rd, Src2) y salto (op = 10: cond, L, imm24). El campo cond está en todas, por eso todas pueden ser condicionales.
- Inmediato de datos: 8 bits rotados una cantidad par de posiciones. #0xFF0 es válido; #0x101 no.
- Salto: destino = PC + 8 + 4·imm24.
- Ejemplo: ADD R0, R1, #42 = 0xE281002A.

### Clase 23: datapath de ciclo único

- **Arquitectura**: lo que ve el programador (instrucciones, registros). **Microarquitectura**: cómo está hecho el hardware. Ciclo único: cada instrucción en un solo ciclo.
- Elementos de estado: PC, memoria de instrucciones, archivo de registros, memoria de datos y registro de banderas.
- Recorrido de LDR R1, [R2, #4]: el PC da la dirección, la memoria de instrucciones devuelve la instrucción, R2 sale del archivo de registros, el extensor lleva el inmediato a 32 bits, la ALU suma R2 + 4, la memoria de datos devuelve la word y se escribe en R1. En paralelo se calcula PC + 4.

### Clase 24: unidad de control de ciclo único

- La unidad de control es la versión automática de la palabra de control: mira cond, op, funct y Rd y genera PCSrc, RegWrite, MemWrite, MemtoReg, ALUSrc, ImmSrc, RegSrc y ALUControl.
- Decodificador principal: según el tipo de instrucción (LDR: RegW=1, MemtoReg=1, ALUSrc=1; STR: MemW=1, RegW=0; B: Branch=1). Decodificador de la ALU: con ALUOp = 0 suma; con ALUOp = 1 decodifica ADD/SUB/AND/ORR y genera FlagW. Lógica del PC: PCS = ((Rd == 15) AND RegW) OR Branch.
- **Lógica condicional**: el bloque de chequeo de condición compara el campo cond (bits 31 a 28) con las banderas guardadas y genera CondEx. CondEx entra a compuertas AND con PCS, RegW, MemW y FlagW: PCSrc = PCS·CondEx, RegWrite = RegW·CondEx, MemWrite = MemW·CondEx, FlagWrite = FlagW·CondEx. Si la condición no se cumple, no se escribe nada y la instrucción no tiene efecto. Un BEQ con Z = 0 deja PCSrc = 0 y el PC toma PC + 4.
- Rendimiento: tiempo = instrucciones · CPI · Tc. En ciclo único CPI = 1, pero Tc lo fija LDR, la instrucción más lenta (usa las dos memorias, el archivo de registros y la ALU).

---

## Unidad 11: conversores ADC y DAC

### Clase 25: fundamentos

- Digitalizar: muestreo (discretiza el tiempo), cuantificación (discretiza la amplitud) y codificación (pasa a binario). Cadena: filtro antialiasing, sample & hold, cuantificador, codificador.
- Ecuación ideal: código = 2^N · Vin / Vref; Vout = código · Vref / 2^N. La precisión de la referencia limita la del conversor.
- 1 LSB = Vref / 2^N. Error de cuantización de hasta ±1/2 LSB. En unipolar el fondo de escala exacto nunca se alcanza.
- Ruido de cuantización: valor eficaz q/√12. SNR ideal = 6,02·N + 1,76 dB; cada bit suma unos 6 dB. ENOB = (SNR medida − 1,76) / 6,02.
- Nyquist: fs > 2·B. Si no, aparece aliasing (frecuencias mayores que fs/2 se disfrazan de bajas). El filtro antialiasing va antes del muestreo.
- Exactitud (errores sistemáticos), precisión (repetibilidad) y resolución (1 LSB).
- **Sample & Hold**: llave, capacitor de retención y buffers. En sample (llave cerrada) el capacitor sigue a la entrada; en hold (llave abierta) retiene la tensión del instante de apertura. Sirve para mantener la entrada constante durante la conversión. Sin S&H la entrada no puede variar más de 1 LSB durante la conversión: fmax = 1 / (tc · π · 2^N); con 12 bits y 8 µs, apenas 9,7 Hz.

### Clase 26: DAC, flash y SAR

- DAC de 1 bit: una llave entre Vref y tierra. ADC de 1 bit: un comparador.
- **Divisor Kelvin**: cadena de 2^N resistencias y 2^N llaves; un decodificador cierra una sola llave. Simple, monotónico, bajo glitch; necesita muchas resistencias precisas y su impedancia de salida depende del código.
- **R-2R**: 2N resistencias de dos valores y N llaves. Cada sección divide por 2. Modo tensión: cada llave conecta su rama de 2R a Vref (bit en 1) o tierra (bit en 0) y la salida se toma en el extremo del MSB: Vout = Vref · (D3/2 + D2/4 + D1/8 + D0/16). Impedancia de salida constante y poco glitch; las llaves conmutan tensiones grandes, Vref debe ser de baja impedancia y la ganancia no se ajusta. Modo corriente: las llaves dirigen corrientes a tierra o a la tierra virtual de un operacional, Vout = −Iout · Rf; llaves cerca de 0 V y ganancia ajustable, pero más glitch.
- Ejemplo R-2R con Vref = 5 V y código 1010: 3,125 V. LSB = 0,3125 V.
- **Flash**: 2^N − 1 comparadores en paralelo, código termómetro y codificador de prioridad. El más rápido; crece exponencialmente (8 bits = 255 comparadores) y sufre metaestabilidad.
- **SAR (aproximaciones sucesivas)**: S&H, comparador, DAC interno de N bits y registro SAR con lógica de control. Búsqueda binaria, como una balanza: se pone en 1 el bit más significativo que falta probar, el DAC genera ese valor y el comparador decide; si Vin ≥ VDAC el bit queda en 1, si no vuelve a 0. N comparaciones. Es la arquitectura de casi todos los microcontroladores. Necesita S&H y su linealidad depende del DAC interno.
- SAR de 6 bits con entrada 45: 32 queda, 48 no, 40 queda, 44 queda, 46 no, 45 queda: 101101.
- SAR de 6 bits con entrada 28: 32 no, 16 queda, 24 queda, 28 queda, 30 no, 29 no: 011100.

### Clase 27: ADC de rampa

- Rampa ascendente: un contador cuenta mientras una rampa sube; cuando alcanza Vin, el comparador lo detiene. Depende de R y C.
- Doble rampa: se integra Vin durante un tiempo fijo T y después se integra −Vref contando el tiempo tx hasta volver a cero. RC se cancela: Vin = Vref · tx / T. No depende de R, C ni del reloj; con T = 20 ms rechaza los 50 Hz. Lenta pero exacta (multímetros).

### Clase 28: sobremuestreo, delta y sigma-delta

- **Sobremuestreo**: muestreando a k·fs, el ruido de cuantización se reparte en una banda k veces más ancha. Si se filtra la banda excedente queda 1/k del ruido: SNR = 6,02·N + 1,76 + 10·log10(k) dB (ganancia de proceso). Cuadruplicar fs suma un bit. Además se relaja el filtro antialiasing. Para que la ventaja exista hay que agregar un filtro digital pasa-bajos y un decimador después del ADC.
- **Modulador delta**: transmite solo el cambio (1 bit). Problemas: sobrecarga de pendiente, ruido granular, arranque lento.
- **Sigma-delta de primer orden**: sumador (Vin menos la salida del DAC), un integrador, un comparador (ADC de 1 bit) y un DAC de 1 bit (±Vref) en realimentación; después, filtro digital y decimador. La densidad de unos de la salida representa la entrada. Noise shaping: el lazo es pasa-bajos para la señal y pasa-altos para el ruido, que se empuja a frecuencias altas y el filtro lo elimina. Alta resolución, baja frecuencia, sin ajustes. Desde el tercer orden puede ser inestable.

### Clase 29: subrango y pipeline

- **Subrango**: un ADC grueso da los MSB, un DAC los reconstruye, se resta de la entrada, el residuo se amplifica y un segundo ADC da los LSB. Dos flash de 4 bits usan 30 comparadores en lugar de 255. La corrección digital (bits redundantes, 1,5 bits por etapa) tolera errores del primer ADC.
- **Pipeline**: muchas etapas de subrango separadas por T/H (track & hold). Cada etapa convierte unos pocos bits, resta y amplifica su residuo y se lo pasa a la siguiente; la última es un flash. Los relojes de etapas vecinas se alternan, así todas trabajan a la vez sobre muestras distintas. Registros de retardo juntan los bits de una misma muestra. Sale una muestra por ciclo (alto throughput) con latencia de varios ciclos (por ejemplo 7). Los componentes crecen linealmente con la resolución. La latencia complica los sistemas realimentados, el multiplexado de canales y el disparo único. Es la misma idea que el pipeline de la CPU.

### Comparación de arquitecturas de ADC

- Flash: el más rápido; crece como 2^N.
- SAR: equilibrio entre velocidad y resolución; uso general.
- Doble rampa: muy exacto y rechaza 50 Hz; muy lento.
- Sigma-delta: altísima resolución; baja frecuencia.
- Subrango y pipeline: alta velocidad con pocos comparadores; latencia.
