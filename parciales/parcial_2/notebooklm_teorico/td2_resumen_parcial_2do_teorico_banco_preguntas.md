# Técnicas Digitales II: preguntas de parciales teóricos con respuesta (clases 12 a 29)

Estas son las preguntas reales de los parciales teóricos de 2018, 2019, 2024 y 2025 del Prof. Steiner que entran en el segundo parcial (de RTL a ADC). El profesor repite preguntas, a veces con las mismas palabras. Entre corchetes figura en qué parcial apareció cada una.

---

## Unidad 9: RTL, bloques y unidad procesadora

### P1. Microoperaciones [2019]
**Pregunta:** ¿Qué son las microoperaciones?

**Respuesta:** Son las operaciones elementales que realiza la unidad procesadora en un solo ciclo de reloj. Se hacen con la información guardada en los registros y, en general, modifican el valor de un registro o lo transfieren a otro. Se describen en RTL (lenguaje de transferencia de registros): R2 ← R1, y si dependen de una señal de control, T1: R2 ← R1. Se agrupan en transferencia, aritméticas, lógicas y de corrimiento. En la unidad procesadora cada microoperación corresponde a una palabra de control.

### P2. Señal de control [2019]
**Pregunta:** Describa qué función cumple una señal de control.

**Respuesta:** Es un bit (o grupo de bits) que le dice al datapath qué hacer en un ciclo: selecciona la entrada de un multiplexor (qué registro sale como operando), habilita la escritura de un registro o de la memoria (WE3, RegWrite, MemWrite) o elige la operación de la ALU y del shifter. En RTL aparece como condición: T1: R2 ← R1 ocurre solo si T1 = 1; en el sumador-restador, X elige suma o resta. En la unidad procesadora la da la palabra de control; en la CPU, la unidad de control a partir de la instrucción.

### P3. Sumador-restador de 4 bits [2019]
**Pregunta:** Desarrolle un módulo sumador-restador de 4 bits.

**Respuesta:** 4 full adders en cascada y una XOR en cada bit de B, controladas por X, que también entra como acarreo inicial C0. Con X = 0 la XOR deja pasar B y C0 = 0: S = A + B. Con X = 1 la XOR invierte B y C0 = 1: S = A + not(B) + 1 = A − B (complemento a 2). Banderas: C = C4, V = C4 xor C3, N = S3, Z = NOR de S3 a S0. En RTL: X'T1: R1 ← R1 + R2 y XT1: R1 ← R1 + R2' + 1.

### P4. Archivo de registros [2024 y 2025]
**Pregunta:** Describa el módulo "archivo de registros": (a) su función dentro de la unidad procesadora o datapath; (b) un diagrama con sus entradas y salidas típicas; (c) ¿qué otro módulo tiene evidentes similitudes con el AR y cuáles son sus diferencias?

**Respuesta:**
(a) Agrupa los registros de propósito general y permite accederlos por número. Provee los operandos a la ALU y guarda los resultados. Como ADD R0, R1, R2 lee dos registros y escribe uno en el mismo ciclo, tiene tres puertos: dos de lectura y uno de escritura.
(b) Entradas: A1 y A2 (direcciones a leer), A3 (dirección a escribir), WD3 (dato a escribir), WE3 (habilitación de escritura) y CLK. Salidas: RD1 y RD2. La lectura es combinacional y la escritura síncrona (en el flanco, si WE3 = 1). Por dentro: decodificador de A3 que habilita un registro y dos mux comandados por A1 y A2.
(c) Se parece a la memoria (RAM, memoria de datos): ambas son arreglos de palabras accedidos por dirección con escritura habilitada y sincronizada. Diferencias: el AR es pequeño (16 registros) y la memoria enorme; el AR es multipuerto (2 lecturas y 1 escritura simultáneas) y la memoria suele tener un puerto; el AR está hecho con flip-flops dentro de la CPU y es más rápido; los registros se nombran en todas las instrucciones y la memoria solo se accede con LDR/STR.

### P5. Suma en una ALU de 8 bits y banderas [2025]
**Pregunta:** Una ALU de 8 bits suma 0010 1010 + 1101 1110. (a) Resultado; (b) N, Z, C y V; (c) justifique cada bandera.

**Respuesta:** Resultado 0000 1000 (8) con acarreo de salida 1. N = 0 (bit 7 en 0, resultado positivo). Z = 0 (el resultado no es cero). C = 1 (hubo acarreo del bit 7: sin signo 42 + 222 = 264 no entra en 8 bits). V = 0 (los operandos tienen distinto signo, +42 y −34, y en ese caso nunca hay desborde con signo; 42 − 34 = 8 es correcto; además entra y sale un 1 del bit 7, C8 xor C7 = 0).

---

## Unidad 10: assembler y microarquitectura ARM

### P6. Arquitectura load-store [2019 y 2025]
**Pregunta:** ¿Qué caracteriza a una arquitectura load-store? Ejemplo en ARM. En 2025 fue opción múltiple: (a) una operación aritmética puede además acceder directamente a la memoria; (b) las operaciones que acceden a memoria no permiten realizar operaciones aritméticas o lógicas en forma simultánea; (c) solo un conjunto específico de registros puede usarse para acceder a la memoria.

**Respuesta:** Solo las instrucciones de carga y almacenamiento acceden a memoria; las aritméticas y lógicas trabajan solo con registros o inmediatos. Ejemplo: LDR R1, [R0]; LDR R2, [R0, #4]; ADD R3, R1, R2; STR R3, [R0, #8]. En la opción múltiple solo la (b) es correcta: la (a) describe arquitecturas memoria-registro como x86 y la (c) es falsa porque cualquier registro de uso general sirve como base o destino.

### P7. Opciones del segundo operando [2019]
**Pregunta:** Describa las opciones que poseen las instrucciones de procesamiento de datos para colocar el segundo operando.

**Respuesta:** En OP Rd, Rn, Op2 el Op2 puede ser: un registro (ADD R2, R1, R3); un inmediato (ADD R2, R1, #0x20, 8 bits rotados); un registro desplazado un inmediato (ADD R2, R1, R3, LSL #2); o un registro desplazado lo que indica otro registro (ADD R2, R1, R3, LSL R4). El Op1 siempre es registro; por eso existe RSB.

### P8. Corrimientos lógicos y aritméticos [2019]
**Pregunta:** ¿Qué diferencia tienen los corrimientos lógicos de los aritméticos? ¿Cuáles posee ARM y cómo justifica los faltantes?

**Respuesta:** El lógico llena con ceros; el aritmético conserva el signo (a la derecha copia el MSB, divide con signo). ARM tiene LSL, LSR, ASR, ROR y RRX, como modificadores del Op2. Falta ASL porque daría los mismos bits que LSL. Falta ROL porque rotar n a la izquierda es rotar 32 − n a la derecha (ROL #20 = ROR #12).

### P9. Operaciones con desplazamientos [2024]
**Pregunta:** Cómo se hace con una instrucción de desplazamiento de ARM: (a) R1 = R1 >> 4; (b) R1 = R1/4 sin signo; (c) R1 = R1/8 con signo; (d) R1 = R1·4 con signo; (e) rotar R1 a la izquierda 5 bits.

**Respuesta:** (a) LSR R1, R1, #4 (si fuera << 4, LSL #4). (b) LSR R1, R1, #2. (c) ASR R1, R1, #3. (d) LSL R1, R1, #2 (no existe ASL). (e) ROR R1, R1, #27 (no existe ROL).

### P10. Banderas con y sin signo [2019 y 2024]
**Pregunta:** Defina las banderas de uso exclusivo para números con signo y sin signo; qué información dan; dé 2 ejemplos de información errónea cuando una bandera se usa con el tipo de número que no corresponde.

**Respuesta:** N y V son exclusivas de números con signo; C de números sin signo; Z sirve para ambos. N copia el bit 31 (negativo). V indica desborde con signo (comparando acarreos de los bits 30 y 31). C es el acarreo del bit 31 (desborde sin signo; en restas, C = 1 es "sin préstamo", A ≥ B). Z indica resultado cero. Errores: 0x80000000 tiene N = 1 pero sin signo es positivo; −1 + 1 da C = 1 aunque con signo el 0 es correcto; 0x7FFFFFFF + 1 da V = 1 aunque sin signo es correcto; usar GT con variables unsigned compara mal 0xFFFFFFFF contra 1.

### P11. B y BL [2019]
**Pregunta:** ¿Cuál es la diferencia entre B y BL?

**Respuesta:** Ambas son saltos relativos al PC. B solo carga el PC con el destino (if, for, while). BL además guarda en LR la dirección de la instrucción siguiente para volver con MOV PC, LR (llamado a función). Se distinguen por el bit L. Una función que hace BL pisa su LR y debe guardarlo (nonleaf).

### P12. Pipeline y saltos [2024]
**Pregunta:** ¿Qué es el pipeline? ¿Cómo afecta a un salto?

**Respuesta:** Técnica en la que varias instrucciones se superponen en la ejecución, dividida en etapas (búsqueda, decodificación, ejecución) que trabajan a la vez sobre instrucciones distintas, como una línea de montaje. En un salto, que se resuelve en ejecución, las dos instrucciones ya buscadas se descartan y se pierden 2 ciclos. Se mitiga con ejecución condicional o predicción de saltos.

### P13. Modos de direccionamiento [2019]
**Pregunta:** Nombre los modos de direccionamiento y escriba un ejemplo de cada uno.

**Respuesta:** Offset: LDR R0, [R1, #4] (base sin cambio; también [R1, R2] y [R1, R2, LSL #2]). Pre-indexado: LDR R0, [R1, #4]! (actualiza la base y accede en la nueva). Post-indexado: LDR R0, [R1], #4 (accede en la base y después la actualiza). En instrucciones de datos, operando registro o inmediato.

### P14. Stack full descending con STR y LDM [2024 y 2025]
**Pregunta:** (a) Guardar R5, R7 y R8 en la pila usando solo STR y aritméticas; (b) recuperarlos con una sola instrucción LDM.

**Respuesta:** Full descending: SP apunta al último dato guardado y la pila crece hacia direcciones menores. (a) SUB SP, SP, #12; STR R5, [SP]; STR R7, [SP, #4]; STR R8, [SP, #8] (o con pre-indexado STR R8, [SP, #-4]!, luego R7, luego R5). (b) LDMFD SP!, {R5, R7, R8} (= LDMIA), que carga el registro menor desde la dirección más baja y deja SP como estaba.

### P15. Preservación de registros, verdadero o falso [2025]
**Pregunta:** (a) LR solo necesita guardarse si la subrutina llama a otra función; (b) R0 a R3 deben ser guardados obligatoriamente por el callee antes de usarlos; (c) los registros que usa el caller deben ser siempre guardados por el callee aunque no los modifique.

**Respuesta:** (a) Verdadera: LR solo cambia al ejecutar BL. (b) Falsa: R0 a R3 son no preservados; el callee los usa libremente y si el caller los necesita los guarda él. (c) Falsa: el callee solo guarda los preservados (R4 a R11, y LR si es nonleaf) que efectivamente modifica.

### P16. Funciones leaf y nonleaf [2019]
**Pregunta:** ¿Cuál es la diferencia entre una función leaf y una nonleaf?

**Respuesta:** Leaf no llama a otra función; nonleaf sí. La nonleaf debe guardar LR en el stack porque su BL lo pisa, y debe preservar lo que necesite a través de la llamada. Ejemplo: STMFD SP!, {R4, LR} al entrar y LDMFD SP!, {R4, PC} al salir. Una recursiva es nonleaf.

### P17. Lenguaje máquina y ensamblador [2024]
**Pregunta:** Defina qué es el lenguaje máquina y qué diferencia tiene con el ensamblador.

**Respuesta:** Lenguaje máquina: representación binaria de las instrucciones, lo único que ejecuta el hardware; en ARM, 32 bits con campos cond, op, funct, Rn, Rd y operando. Ensamblador: las mismas instrucciones con mnemónicos legibles; el programa ensamblador las traduce casi uno a uno (salvo directivas, etiquetas y pseudo-instrucciones). Ejemplo: ADD R0, R1, #42 = 0xE281002A.

### P18. Mecanismo de hardware de la ejecución condicional [2025]
**Pregunta:** Describa el mecanismo de hardware que evita que una instrucción se ejecute cuando su condición no se cumple (por ejemplo, un BEQ con Z = 0). ¿Qué señales de control se ven afectadas?

**Respuesta:** La lógica condicional compara el campo cond (bits 31 a 28) con las banderas guardadas y genera CondEx. CondEx entra a compuertas AND: PCSrc = PCS·CondEx, RegWrite = RegW·CondEx, MemWrite = MemW·CondEx, FlagWrite = FlagW·CondEx. Si CondEx = 0 no se escribe nada. En el BEQ con Z = 0, PCSrc = 0 y el PC toma PC + 4.

---

## Unidad 11: conversores

### P19. Sample & Hold [2018]
**Pregunta:** Describa cómo funciona un muestreo y retención y su utilidad.

**Respuesta:** Llave, capacitor de retención y buffers. En sample la llave está cerrada y el capacitor sigue a la entrada; en hold se abre y el capacitor retiene la tensión. Sirve para mantener constante la entrada del ADC durante la conversión. Sin S&H la señal no puede variar más de 1 LSB durante la conversión: fmax = 1/(tc·π·2^N), por ejemplo 9,7 Hz con 12 bits y 8 µs.

### P20. Llaves en DAC Kelvin y R-2R [2018]
**Pregunta:** ¿Cuántas llaves son necesarias en un DAC Kelvin y en un DAC R-2R de N bits?

**Respuesta:** Kelvin: 2^N llaves (y 2^N resistencias); un decodificador cierra una sola. R-2R: N llaves (y 2N resistencias de dos valores), una por bit.

### P21. DAC R-2R [2024 y 2025]
**Pregunta:** Explique el principio de funcionamiento de un DAC R-2R (de 4 bits, en modo tensión o corriente).

**Respuesta:** Red escalera con R en serie y 2R en cada rama, terminada en 2R. Desde cualquier nodo la red ve 2R, por eso cada sección divide por 2. En modo tensión cada llave conecta su rama a Vref (1) o tierra (0) y la salida se toma en el nodo del MSB: Vout = Vref·(D3/2 + D2/4 + D1/8 + D0/16). Con 5 V y 1010 da 3,125 V. Impedancia de salida constante; Vref de baja impedancia; ganancia no ajustable. En modo corriente las llaves dirigen corrientes a la tierra virtual de un operacional: Vout = −Iout·Rf; ganancia ajustable, más glitch.

### P22. ADC de aproximaciones sucesivas [2024 y 2025]
**Pregunta:** Diagrama de bloques del SAR y explicación paso a paso de su algoritmo.

**Respuesta:** Bloques: S&H, comparador, DAC interno de N bits y registro SAR con lógica de control. Algoritmo: el S&H retiene la entrada; se pone en 1 el MSB; el comparador decide si queda (Vin ≥ VDAC) o vuelve a 0; se repite con cada bit hasta el LSB; tras N comparaciones se activa fin de conversión. Es una búsqueda binaria.

### P23. Pasos del SAR con entrada 28 [2018]
**Pregunta:** Para una entrada igual a 28, detalle los pasos del SAR (6 bits).

**Respuesta:** 100000 (32) no, queda 000000; 010000 (16) sí; 011000 (24) sí; 011100 (28) sí; 011110 (30) no; 011101 (29) no. Resultado 011100 = 28. Siempre hace N pasos.

### P24. Sigma-delta de primer orden [2018]
**Pregunta:** Dibuje el esquema de un ADC sigma-delta simple de primer orden.

**Respuesta:** Sumador (Vin menos la salida del DAC), un integrador (primer orden), comparador (ADC de 1 bit) y DAC de 1 bit (±Vref) en realimentación; la salida de 1 bit a k·fs entra a un filtro digital y decimador que entrega N bits a fs. La densidad de unos representa la entrada; el lazo empuja el ruido a frecuencias altas (noise shaping).

### P25. Sobremuestreo [2018]
**Pregunta:** ¿Qué ventajas tiene sobremuestrear una señal? ¿Qué debo sumar al ADC para que esa ventaja se pueda concretar?

**Respuesta:** El ruido de cuantización se reparte en una banda k veces más ancha; la SNR sube 10·log10(k) dB (cuadruplicar fs suma un bit) y se relaja el filtro antialiasing. Hay que agregar un filtro digital pasa-bajos que elimine el ruido fuera de banda y un decimador.

### P26. ADC pipeline [2018 y 2024]
**Pregunta:** Diagrama y principio de funcionamiento de un ADC pipeline.

**Respuesta:** Etapas en cascada separadas por T/H; cada una tiene un ADC de pocos bits, un DAC, un restador y un amplificador del residuo; la última es un flash. Relojes alternados: todas las etapas trabajan a la vez sobre muestras distintas. Registros de retardo alinean los bits y la corrección digital compensa errores. Una muestra por ciclo con latencia de varios ciclos; componentes lineales con la resolución; la latencia complica lazos realimentados, multiplexado y disparo único.
