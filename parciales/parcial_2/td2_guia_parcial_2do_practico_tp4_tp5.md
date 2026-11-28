# 🎯 Guía de Práctica Dirigida para el 2do Parcial Práctico (TP4 + TP5)
**Materia:** Técnicas Digitales II (4to Año) — UTN FRC  
**Cátedra:** Dr. Ing. Guillermo Steiner (Teórico) / Dra. Ing. Estefanía Pereyra (Práctico)  
**Temas:** 
1. **TP4:** Sistemas Operativos en Tiempo Real (FreeRTOS v10.x + CMSIS en STM32F103)  
2. **TP5:** Microarquitectura de CPU, Datapath RTL y Unidad Procesadora Harvard (SystemVerilog)  
**Metodología:** Práctica progresiva de menor a mayor dificultad, con consignas dirigidas para resolver **a mano** y en código.

---

## 📋 Índice de la Práctica
- [Bloque A: TP4 — FreeRTOS y Concurrencia en STM32F103](#bloque-a-tp4--freertos-y-concurrencia-en-stm32f103)
  - [Nivel 1: Tarea Elemental y Retardos No Bloqueantes (`vTaskDelay`)](#nivel-1-tarea-elemental-y-retardos-no-bloqueantes-vtaskdelay)
  - [Nivel 2: Multitarea Concurrente, Prioridades y Telemetría Serie (UART)](#nivel-2-multitarea-concurrente-prioridades-y-telemetría-serie-uart)
  - [Nivel 3: Medición de CPU Ociosa con Idle Hook (`vApplicationIdleHook`)](#nivel-3-medición-de-cpu-ociosa-con-idle-hook-vapplicationidlehook)
  - [Nivel 4: Comunicación entre Tareas mediante Colas (`Queue`)](#nivel-4-comunicación-entre-tareas-mediante-colas-queue)
  - [Nivel 5: Sincronización entre ISR y Tarea con Semáforo Binario (`FromISR`)](#nivel-5-sincronización-entre-isr-y-tarea-con-semáforo-binario-fromisr)
  - [Nivel 6: El Sistema Completo del TP4 Integrado](#nivel-6-el-sistema-completo-del-tp4-integrado)
- [Bloque B: TP5 — CPU RTL, ALU, Datapath y Arquitectura Harvard](#bloque-b-tp5--cpu-rtl-alu-datapath-y-arquitectura-harvard)
  - [Nivel 7: Transferencia Condicional entre Registros (RTL de Morris Mano)](#nivel-7-transferencia-condicional-entre-registros-rtl-de-morris-mano)
  - [Nivel 8: Banco de Registros ($2^m \times n$ / Register File)](#nivel-8-banco-de-registros-2m-times-n--register-file)
  - [Nivel 9: Circuito Aritmético de 1 Bit y 4 Bits (Deducción del Operando $Y$)](#nivel-9-circuito-aritmético-de-1-bit-y-4-bits-deducción-del-operando-y)
  - [Nivel 10: Unidad Aritmético-Lógica (ALU) Completa y MUX de Salida](#nivel-10-unidad-aritmético-lógica-alu-completa-y-mux-de-salida)
  - [Nivel 11: Banderas de Estado ($V, C, N, Z$) y Cálculo Numérico a Mano](#nivel-11-banderas-de-estado-v-c-n-z-y-cálculo-numérico-a-mano)
  - [Nivel 12: Unidad de Corrimiento Combinacional (Shifter de 4 Bits)](#nivel-12-unidad-de-corrimiento-combinacional-shifter-de-4-bits)
  - [Nivel 13: La Palabra de Control (14 bits) y Microoperaciones](#nivel-13-la-palabra-de-control-14-bits-y-microoperaciones)
  - [Nivel 14: Unidad Procesadora Harvard Completa (Top-Level DataPath)](#nivel-14-unidad-procesadora-harvard-completa-top-level-datapath)
- [Solucionario y Checkpoints de Autocorrección](#solucionario-y-checkpoints-de-autocorrección)

---

# Bloque A: TP4 — FreeRTOS y Concurrencia en STM32F103

> 💡 **Cheatsheet Rápido de APIs de FreeRTOS:**
> - Crear Tarea: `BaseType_t xTaskCreate(TaskFunction_t pxTaskCode, const char *pcName, uint16_t usStackDepth, void *pvParameters, UBaseType_t uxPriority, TaskHandle_t *pxCreatedTask);`
> - Retardo: `void vTaskDelay(const TickType_t xTicksToDelay);` con `pdMS_TO_TICKS(ms)`.
> - Crear Cola: `QueueHandle_t xQueueCreate(UBaseType_t uxQueueLength, UBaseType_t uxItemSize);`
> - Enviar a Cola: `BaseType_t xQueueSend(QueueHandle_t xQueue, const void *pvItemToQueue, TickType_t xTicksToWait);`
> - Recibir de Cola: `BaseType_t xQueueReceive(QueueHandle_t xQueue, void *pvBuffer, TickType_t xTicksToWait);`
> - Crear Semáforo: `SemaphoreHandle_t xSemaphoreCreateBinary(void);`
> - Dar Semáforo en ISR: `BaseType_t xSemaphoreGiveFromISR(SemaphoreHandle_t xSemaphore, BaseType_t *pxHigherPriorityTaskWoken);`
> - Tomar Semáforo: `BaseType_t xSemaphoreTake(SemaphoreHandle_t xSemaphore, TickType_t xTicksToWait);`
> - Yield en ISR: `portYIELD_FROM_ISR(xHigherPriorityTaskWoken);`

---

### Nivel 1: Tarea Elemental y Retardos No Bloqueantes (`vTaskDelay`)
**Objetivo:** Implementar la tarea Blinky en PC13 a 5 Hz (período = 200 ms -> 100 ms ON, 100 ms OFF).

#### Pasos Dirigidos:
1. **Configuración de GPIO en CMSIS:**
   - Prender reloj del puerto C en `RCC->APB2ENR` (bit 4: `RCC_APB2ENR_IOPCEN`).
   - Configurar PC13 como Salida Push-Pull a 2 MHz: limpiar bits 20 a 23 en `GPIOC->CRH` (`GPIOC->CRH &= ~(0xF << 20)`) y escribir `0x2 << 20`.
2. **Estructura de la Función de Tarea:**
   - Prototipo: `void vTareaBlinky(void *pvParameters)`.
   - Bucle infinito: `while(1) { ... }` (¡las tareas nunca deben hacer `return`!).
   - Invertir el pin: `GPIOC->ODR ^= (1 << 13);`.
   - Retardo exacto: `vTaskDelay(pdMS_TO_TICKS(100));`.
3. **Creación y Lanzamiento:**
   - En `main()`, llamar a `xTaskCreate(vTareaBlinky, "Blinky", configMINIMAL_STACK_SIZE, NULL, tskIDLE_PRIORITY + 2, NULL);`.
   - Iniciar el planificador: `vTaskStartScheduler();`.

> ⚠️ **Pregunta Trampa de Parcial:** ¿Por qué usar un bucle `for(int i=0; i<100000; i++);` dentro de una tarea de FreeRTOS destruye el sistema?  
> *Respuesta:* Porque es un retardo bloqueante por consumo activo (*busy-waiting*). Durante todo ese tiempo la CPU permanece al 100% en esa tarea, impidiendo que tareas de menor prioridad (como telemetría o idle) puedan ejecutarse, provocando inanición (*starvation*). En cambio, `vTaskDelay()` pasa la tarea al estado **Blocked**, cediendo la CPU inmediatamente.

---

### Nivel 2: Multitarea Concurrente, Prioridades y Telemetría Serie (UART)
**Objetivo:** Transmitir periódicamente una cadena por USART1 cada 2 segundos con menor prioridad que Blinky (`tskIDLE_PRIORITY + 1`).

#### Pasos Dirigidos:
1. **Inicialización de USART1 a 115200 bps (APB2 @ 72 MHz):**
   - Habilitar relojes de `GPIOA` y `USART1` en `RCC->APB2ENR`.
   - Configurar PA9 (TX) como Salida Función Alternativa Push-Pull a 50 MHz (`Modo = 0xB`).
   - Calcular BRR para 115200: $\text{USARTDIV} = \frac{72\times 10^6}{16 \times 115200} = 39.0625 \implies \text{BRR} = \texttt{0x0271}$.
   - Habilitar transmisión y módulo: `USART1->CR1 |= USART_CR1_TE | USART_CR1_UE;`.
2. **Función de Envío:**
   ```c
   void uart_send_char(char c) {
       while (!(USART1->SR & USART_SR_TXE));
       USART1->DR = (uint8_t)c;
   }
   ```
3. **Tarea de Telemetría:**
   ```c
   void vTareaTelemetria(void *pvParameters) {
       while (1) {
           uart_send_str("Sistema FreeRTOS Ejecutando...\r\n");
           vTaskDelay(pdMS_TO_TICKS(2000));
       }
   }
   ```
4. **Análisis de Prioridades:**
   - Si Blinky tiene prioridad 2 y Telemetría prioridad 1: cuando transcurren los 100 ms de Blinky, el SysTick despierta a Blinky, que **desaloja inmediatamente** a Telemetría. Al terminar de conmutar el LED y volver a llamar a `vTaskDelay()`, la CPU regresa a Telemetría donde había quedado.

---

### Nivel 3: Medición de CPU Ociosa con Idle Hook (`vApplicationIdleHook`)
**Objetivo:** Implementar un contador en la tarea inactiva del sistema (*Idle Task*) para medir el tiempo libre de la CPU.

#### Pasos Dirigidos:
1. **Configuración del Kernel:** En `FreeRTOSConfig.h`, verificar `#define configUSE_IDLE_HOOK 1`.
2. **Contador Global:** `volatile uint32_t g_idle_counter = 0;`.
3. **Implementación del Hook:**
   ```c
   void vApplicationIdleHook(void) {
       g_idle_counter++; // Se ejecuta únicamente cuando ninguna otra tarea está lista (Ready)
   }
   ```
4. **Lectura y Envío en Telemetría:**
   - Cada 2000 ms, la tarea de telemetría lee `g_idle_counter`, lo formatea (`sprintf`) y lo pone a cero.
   - Si la CPU tiene poca carga, `g_idle_counter` acumulará millones de cuentas. Si hay tareas pesadas, el contador disminuirá drásticamente.

---

### Nivel 4: Comunicación entre Tareas mediante Colas (`Queue`)
**Objetivo:** Resolver el patrón Productor-Consumidor. El productor genera/lee una muestra analógica cada 100 ms y la envía por una cola FIFO; el consumidor la recibe y la envía por UART.

#### Pasos Dirigidos:
1. **Creación de la Cola:**
   ```c
   QueueHandle_t xAdcQueue = NULL;
   // En main():
   xAdcQueue = xQueueCreate(10, sizeof(uint16_t));
   ```
2. **Tarea Productora (Envío por Copia de Valor):**
   ```c
   void vTareaProductor(void *pvParameters) {
       uint16_t muestra = 0;
       while (1) {
           muestra = leer_adc(); // O simulación
           // Enviar a la cola con timeout de 10 ms
           xQueueSend(xAdcQueue, &muestra, pdMS_TO_TICKS(10));
           vTaskDelay(pdMS_TO_TICKS(100));
       }
   }
   ```
3. **Tarea Consumidora (Recepción Bloqueante):**
   ```c
   void vTareaConsumidor(void *pvParameters) {
       uint16_t dato = 0;
       char msg[32];
       while (1) {
           // Bloqueado hasta que haya un elemento en la cola:
           if (xQueueReceive(xAdcQueue, &dato, portMAX_DELAY) == pdPASS) {
               snprintf(msg, sizeof(msg), "Muestra: %u\r\n", dato);
               uart_send_str(msg);
           }
       }
   }
   ```

---

### Nivel 5: Sincronización entre ISR y Tarea con Semáforo Binario (`FromISR`)
**Objetivo:** Sincronizar la finalización de una conversión del ADC con la tarea de procesamiento usando un semáforo binario sin espera activa.

#### Pasos Dirigidos:
1. **Creación del Semáforo:**
   ```c
   SemaphoreHandle_t xAdcSem = xSemaphoreCreateBinary();
   ```
2. **Rutina de Interrupción del ADC (`Top-Half`):**
   ```c
   void ADC1_2_IRQHandler(void) {
       BaseType_t xHigherPriorityTaskWoken = pdFALSE;
       if (ADC1->SR & ADC_SR_EOC) {
           g_adc_raw = ADC1->DR; // Lee dato y limpia flag EOC
           // Entregar semáforo en contexto de interrupción:
           xSemaphoreGiveFromISR(xAdcSem, &xHigherPriorityTaskWoken);
           // Solicitar cambio de contexto inmediato si despertó a una tarea de mayor prioridad:
           portYIELD_FROM_ISR(xHigherPriorityTaskWoken);
       }
   }
   ```
3. **Tarea de Procesamiento (`Bottom-Half`):**
   ```c
   void vTareaProcesarADC(void *pvParameters) {
       while (1) {
           // Esperar el semáforo entregado por la ISR:
           xSemaphoreTake(xAdcSem, portMAX_DELAY);
           // Ahora procesar la muestra y enviarla a la cola:
           xQueueSend(xAdcQueue, (void*)&g_adc_raw, 0);
       }
   }
   ```

---

### Nivel 6: El Sistema Completo del TP4 Integrado
Integrá todo en `practica_parcial_tp4.c`:
1. `usart1_init_cmsis()`
2. `adc1_init_cmsis()`
3. Creación de semáforo binario y cola.
4. Creación de tareas con prioridades:
   - `Blinky` (prioridad 3)
   - `ProcesarADC` (prioridad 2)
   - `Telemetria` (prioridad 1)
5. `vTaskStartScheduler()`

---

# Bloque B: TP5 — CPU RTL, ALU, Datapath y Arquitectura Harvard

> 💡 **Cheatsheet de la Arquitectura de Morris Mano (Harvard):**
> - **Registros:** $R_0, R_1, R_2, R_3$ (4 registros de 4 bits).
> - **Palabra de Control (14 bits):**
>   $$\{Load\_En, DA[1:0], AA[1:0], BA[1:0], MB, FS[4:0], MD\}$$
>   - $DA$: Registro Destino (escritura sincrónica).
>   - $AA$: Operando $A \to BUS\_A \to Address\_out$.
>   - $BA$: Operando $B \to B\_data$.
>   - $MB$: $0 \implies BUS\_B = B\_data$; $1 \implies BUS\_B = Constant\_IN$.
>   - $FS$: Función de la FU ($FS[4]=0 \implies \text{ALU}$; $FS[4]=1 \implies \text{Shifter}$).
>   - $MD$: $0 \implies D\_data = F$ (interno FU); $1 \implies D\_data = Data\_in$ (memoria).
> - **Banderas de Estado:**
>   - $Z = \overline{\bigvee F[i]}$ (Cero)
>   - $N = F[3]$ (Signo negativo)
>   - $C = C_4$ (Acarreo del sumador)
>   - $V = C_4 \oplus C_3$ (Desborde en Complemento a 2)

---

### Nivel 7: Transferencia Condicional entre Registros (RTL de Morris Mano)
**Objetivo:** Deducir el circuito y escribir en SystemVerilog el control de transferencias:
- $T_0: R_1 \leftarrow R_2$
- $T_1: R_2 \leftarrow R_3$
- $T_2: R_3 \leftarrow R_0$

#### Tabla a Completar a Mano:
| Estado Activo | Bus Seleccionado ($S_1 S_0$) | Registro que carga ($Load$) | Transferencia Ejecutada |
| :---: | :---: | :---: | :---: |
| $T_0 = 1$ | `10` (R2) | $Load\_R1 = 1$ | $R_1 \leftarrow R_2$ |
| $T_1 = 1$ | `11` (R3) | $Load\_R2 = 1$ | $R_2 \leftarrow R_3$ |
| $T_2 = 1$ | `00` (R0) | $Load\_R3 = 1$ | $R_3 \leftarrow R_0$ |

#### Código SystemVerilog en `practica_parcial_tp5.sv` (Ejercicio 1):
```systemverilog
always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        R1 <= 4'b0; R2 <= 4'b0; R3 <= 4'b0;
    end else begin
        if (T[0]) R1 <= R2;
        if (T[1]) R2 <= R3;
        if (T[2]) R3 <= R0;
    end
end
```

---

### Nivel 8: Banco de Registros ($2^m \times n$ / Register File)
**Objetivo:** Describir un banco de 4 registros de 4 bits con dos lecturas combinacionales simultáneas y una escritura sincrónica.

#### Esquema Conceptual:
```mermaid
graph LR
    CLK[clk] --> RF[Banco de Registros 4x4]
    LOAD[load_en] --> RF
    DA[DA 1:0] --> RF
    DDATA[D_data 3:0] --> RF
    AA[AA 1:0] --> MUXA[MUX A 4:1]
    BA[BA 1:0] --> MUXB[MUX B 4:1]
    RF --> MUXA --> ADATA[A_data 3:0]
    RF --> MUXB --> BDATA[B_data 3:0]
```

#### Código en `practica_parcial_tp5.sv` (Ejercicio 2):
```systemverilog
logic [3:0] rf [0:3];

// Lectura puramente combinacional:
assign A_data = rf[AA];
assign B_data = rf[BA];

// Escritura sincrónica:
always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        rf[0] <= 4'b0; rf[1] <= 4'b0;
        rf[2] <= 4'b0; rf[3] <= 4'b0;
    end else if (load_en) begin
        rf[DA] <= D_data;
    end
end
```

---

### Nivel 9: Circuito Aritmético de 1 Bit y 4 Bits (Deducción del Operando $Y$)
**Objetivo:** Deducir la lógica del circuito aritmético a partir de la tabla canónica:

| $S_1$ | $S_0$ | Operando $Y$ | $C_{in} = 0 \implies F$ | $C_{in} = 1 \implies F$ | Función |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 0 | 0 | $0$ | $A$ | $A + 1$ | Transferencia / Incremento |
| 0 | 1 | $B$ | $A + B$ | $A + B + 1$ | Adición binaria |
| 1 | 0 | $\overline{B}$ | $A + \overline{B}$ | $A + \overline{B} + 1$ | Suma complemento 1 / **Resta Ca2** |
| 1 | 1 | $4'\text{b}1111$ (-1) | $A - 1$ | $A$ | Decremento / Transferencia |

#### Deducción de la Ecuación del Bit $Y_i$:
Tabla de verdad de $Y_i$ en función de $B_i, S_1, S_0$:
- Para $S_1 S_0 = 00 \implies Y_i = 0$
- Para $S_1 S_0 = 01 \implies Y_i = B_i$
- Para $S_1 S_0 = 10 \implies Y_i = \overline{B_i}$
- Para $S_1 S_0 = 11 \implies Y_i = 1$

Mapa de Karnaugh:
$$Y_i = B_i S_0 + \overline{B_i} S_1$$
Sumador de 4 bits:
$$\{C_{out}, F\} = A + Y + C_{in}$$

---

### Nivel 10: Unidad Aritmético-Lógica (ALU) Completa y MUX de Salida
**Objetivo:** Integrar la sección aritmética ($S_2=0$) y la lógica ($S_2=1$) bajo el campo $FS[3:0] = \{S_2, S_1, S_0, C_{in}\}$.

| Código $FS[3:0]$ | Tipo | Operación | Explicación |
| :---: | :---: | :---: | :---: |
| `0000` | Aritmética | $F = A$ | Transferencia directa |
| `0001` | Aritmética | $F = A + 1$ | Incremento |
| `0010` | Aritmética | $F = A + B$ | **Suma binaria sin acarreo** |
| `0011` | Aritmética | $F = A + B + 1$ | Suma binaria con acarreo |
| `0100` | Aritmética | $F = A + \overline{B}$ | Suma con complemento a 1 |
| `0101` | Aritmética | $F = A + \overline{B} + 1$ | **Sustracción en Complemento a 2 ($A - B$)** |
| `0110` | Aritmética | $F = A - 1$ | Decremento |
| `1000` | Lógica | $F = A \land B$ | AND bit a bit ($V=0, C=0$) |
| `1010` | Lógica | $F = A \lor B$ | OR bit a bit ($V=0, C=0$) |
| `1100` | Lógica | $F = A \oplus B$ | XOR bit a bit ($V=0, C=0$) |
| `1110` | Lógica | $F = \overline{A}$ | NOT bit a bit ($V=0, C=0$) |

---

### Nivel 11: Banderas de Estado ($V, C, N, Z$) y Cálculo Numérico a Mano
**Objetivo:** Calcular a mano el valor exacto de las 4 banderas para operaciones de 4 bits.

#### Ecuaciones Booleanas:
1. **$Z$ (Cero):** $Z = \overline{F[3] \lor F[2] \lor F[1] \lor F[0]}$.
2. **$N$ (Negativo):** $N = F[3]$ (bit más significativo en Ca2).
3. **$C$ (Acarreo):** $C = C_4$ (acarreo que sale del bit 3 hacia el bit 4).
4. **$V$ (Desborde con signo):** $V = C_4 \oplus C_3$.
   *(Ocurre desborde si el acarreo que entra al bit de signo difiere del acarreo que sale).*

---

#### ✍️ Ejercicio Práctico a Mano 1: Adición con Desborde Positivo
Operación: $A = +5$, $B = +3$.
- Representación en 4 bits con signo:
  - $A = 0101_2$ ($+5$)
  - $B = 0011_2$ ($+3$)
  - $C_{in} = 0$
- Suma bit a bit:
  ```text
       c4 c3 c2 c1 c0
        0  1  1  0  0
        -------------
        A:   0  1  0  1  (5)
        B:   0  0  1  1  (3)
        -------------
        F:   1  0  0  0  (8 en no signado / -8 en Ca2)
  ```
- **Acarreos:** $C_3 = 1$, $C_4 = 0$.
- **Banderas:**
  - $V = C_4 \oplus C_3 = 0 \oplus 1 = \mathbf{1}$ (¡Desborde! Sumamos dos positivos y dio negativo).
  - $C = C_4 = \mathbf{0}$.
  - $N = F[3] = \mathbf{1}$.
  - $Z = \mathbf{0}$.
  - Vector: $\{V, C, N, Z\} = \{1, 0, 1, 0\}$.

---

#### ✍️ Ejercicio Práctico a Mano 2: Sustracción en Complemento a 2
Operación: $A = 8$ ($1000_2$), $B = 3$ ($0011_2$).
- Fórmula de resta: $A + \overline{B} + 1$.
- Complemento a 1 de $B$: $\overline{0011_2} = 1100_2$.
- $C_{in} = 1$.
- Suma:
  ```text
       c4 c3 c2 c1 c0
        1  0  0  0  1
        -------------
        A:   1  0  0  0  (8)
       ~B:   1  1  0  0
      Cin:            1
        -------------
        F:   0  1  0  1  (5)
  ```
- **Acarreos:** $C_3 = 0$, $C_4 = 1$.
- **Banderas:**
  - $V = C_4 \oplus C_3 = 1 \oplus 0 = \mathbf{1}$ (En interpretación con signo: $-8 - 3 = -11$, fuera de $[-8, +7]$).
  - $C = C_4 = \mathbf{1}$ ($C=1$ indica que $A \ge B$, ausencia de préstamo).
  - $N = F[3] = \mathbf{0}$ (positivo).
  - $Z = \mathbf{0}$.
  - Vector: $\{V, C, N, Z\} = \{1, 1, 0, 0\}$.

---

### Nivel 12: Unidad de Corrimiento Combinacional (Shifter de 4 Bits)
**Objetivo:** Implementar los corrimientos en paralelo mediante multiplexores de selección $H[1:0]$:

| $H[1:0]$ | Operación | Función SystemVerilog |
| :---: | :---: | :---: |
| `00` | Transferencia | $Y = B$ |
| `01` | Corrimiento Izq (SHL) | $Y = \{B[2:0], 1'b0\}$ |
| `10` | Corrimiento Der (SHR) | $Y = \{1'b0, B[3:1]\}$ |
| `11` | Puesta a cero | $Y = 4'b0000$ |

---

### Nivel 13: La Palabra de Control (14 bits) y Microoperaciones
**Objetivo:** Codificar y decodificar a mano palabras de control de la CPU Harvard.

Formato:
$$\text{Palabra} = \{ Load\_En (1), DA[1:0] (2), AA[1:0] (2), BA[1:0] (2), MB (1), FS[4:0] (5), MD (1) \}$$

#### ✍️ Ejercicios de Codificación a Mano:

1. **Cargar dato externo $5$ en $R_0$:**
   - $Load = 1$, $DA = 00$ ($R_0$), $AA = 00$, $BA = 00$, $MB = 0$, $FS = 00000$, $MD = 1$ (Memoria).
   - Binario: `1 00 00 00 0 00000 1` $\implies$ `10 0000 0000 0001` $\implies$ **`0x2001`**.

2. **Cargar dato externo $3$ en $R_1$:**
   - $Load = 1$, $DA = 01$ ($R_1$), $AA = 00$, $BA = 00$, $MB = 0$, $FS = 00000$, $MD = 1$.
   - Binario: `1 01 00 00 0 00000 1` $\implies$ `10 1000 0000 0001` $\implies$ **`0x2801`**.

3. **Sumar $R_2 \leftarrow R_0 + R_1$:**
   - $Load = 1$, $DA = 10$ ($R_2$), $AA = 00$ ($R_0$), $BA = 01$ ($R_1$), $MB = 0$ ($B\_data$), $FS = 00010$ (Suma), $MD = 0$ (FU).
   - Binario: `1 10 00 01 0 00010 0` $\implies$ `11 0000 1000 0100` $\implies$ **`0x3084`**.

4. **Restar $R_3 \leftarrow R_2 - R_1$:**
   - $Load = 1$, $DA = 11$ ($R_3$), $AA = 10$ ($R_2$), $BA = 01$ ($R_1$), $MB = 0$, $FS = 00101$ (Resta), $MD = 0$.
   - Binario: `1 11 10 01 0 00101 0` $\implies$ `11 1110 0100 1010` $\implies$ **`0x3E4A`** (o `0x3C8A` según mapeo de buses).

5. **Decodificación Inversa:**
   - Dada la palabra `0x2044`:
     - Binario: `10 0000 0100 0100`
     - $Load = 1$, $DA = 00$ ($R_0$), $AA = 00$ ($R_0$), $BA = 00$, $MB = 1$ ($Constant\_IN$), $FS = 00010$ (Suma), $MD = 0$.
     - **Microoperación ejecutada:** $R_0 \leftarrow R_0 + Constant\_IN$.

---

### Nivel 14: Unidad Procesadora Harvard Completa (Top-Level DataPath)
Ensamblar en `practica_parcial_tp5.sv` (Ejercicio 7) los 4 módulos:
1. `ej2_register_file`
2. MUX B (`assign bus_b = (MB == 0) ? b_data : constant_in;`)
3. `ej6_function_unit` (ALU + Shifter)
4. MUX D (`assign d_data = (MD == 0) ? f_result : data_in;`)
5. Proyección de salidas: `address_out = bus_a`, `data_out = bus_b`, flags $\{V, C, N, Z\}$.

---

# Solucionario y Checkpoints de Autocorrección

### Checkpoint TP4 (FreeRTOS):
- [ ] ¿El LED parpadea a 5 Hz sin usar ningún `for` o `while` de retardo?
- [ ] ¿La tarea de Telemetría imprime la cuenta de Idle sin colgarse?
- [ ] ¿La ISR del ADC utiliza `xSemaphoreGiveFromISR` y `portYIELD_FROM_ISR`?
- [ ] ¿La cola recibe el dato con copia de valor de 16 bits y el consumidor se bloquea con `portMAX_DELAY`?

### Checkpoint TP5 (SystemVerilog):
- [ ] ¿El generador del segundo operando cumple $Y_i = B_i S_0 + \overline{B_i} S_1$?
- [ ] ¿Las operaciones lógicas fuerzan $C=0$ y $V=0$?
- [ ] ¿En $5+3$ la bandera $V=1$, $C=0$, $N=1$, $Z=0$?
- [ ] ¿En $8-3$ la bandera $V=1$, $C=1$, $N=0$, $Z=0$?
- [ ] ¿La palabra `0x3084` realiza la adición de $R_0+R_1$ en $R_2$?
