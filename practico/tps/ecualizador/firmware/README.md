# Firmware del ecualizador (Blue Pill + FreeRTOS)

STM32F103C8 a 72 MHz, FreeRTOS V11.1, todo por registros (sin HAL).

## Qué hace

| Parte | Qué hace |
|---|---|
| `vTaskAudioADC` (prioridad 2) | Cada 20 ms exactos (`vTaskDelayUntil`) dispara una ráfaga del ADC por DMA: 16 barridos de PA0, PA1 y PA2. Promedia, pasa a una escala de 0 a 48 px (de −40 a 0 dBFS), actualiza la retención de pico (cae 1 px por ciclo) y manda el paquete a `xQueueAudio`. |
| `vTaskUI` (prioridad 1) | Bloqueada en la cola. Por cada paquete manda una línea de telemetría por UART; vacía la cola y dibuja el último paquete en el OLED (unos 40 cuadros por segundo). |
| `EXTI15_10` (PB12) | Comparador de recorte. Sube PB13 apenas entra, para medir el retardo con el osciloscopio, y guarda el momento. El aviso queda 300 ms en pantalla. |
| `EXTI9_5` (PB5) | Pulsador MODO. La ISR solo deshabilita su línea y avisa; `vTaskAudioADC` lee el pin cada 20 ms y cuenta un toque si sigue en bajo al menos 3 lecturas (un pico de ruido no alcanza). Cada toque alterna entre barras y ajuste en el momento: no espera a que lo suelten, y mantenerlo apretado no hace nada más. |
| `DMA1_Channel1` | Fin de la ráfaga del ADC: despierta a la tarea de adquisición. |
| `DMA1_Channel4` | Transmisión de la telemetría por USART1 sin ocupar la CPU. |
| `USB_LP_CAN1_RX0` | USB de la Blue Pill como puerto serie virtual (CDC): la misma telemetría sale por el micro USB. |

## Pines (según la placa)

| Pin | Señal | En la placa |
|---|---|---|
| PA0 | Envolvente de graves | J6 pin 5 (ADC_B) |
| PA1 | Envolvente de medios | J6 pin 6 (ADC_M) |
| PA2 | Envolvente de agudos | J6 pin 7 (ADC_T) |
| PB12 | Recorte, activo en alto (sin recorte Q1 conduce y lo deja en 0 V) | J5 pin 20 (EXTI, Q1 + R39) |
| PB5 | Pulsador MODO, activo en bajo, con el pull-up interno además de R41 | J5 pin 8 (SW1, R41, C27) |
| PB6 / PB7 | I2C1 SCL / SDA del OLED | J7 |
| PA9 / PA10 | USART1 TX / RX, 115200 8N1 | J8 |
| PA11 / PA12 | USB D− / D+ (puerto COM virtual) | micro USB de la Blue Pill |
| PC13 | LED de la Blue Pill: late 1 vez por segundo | — |
| PB13 | Salida de depuración del recorte | pin libre de la Blue Pill |

El anteproyecto decía PB0 y PB1 para el recorte y el pulsador; la placa quedó ruteada con PB12 y PB5.

## Pantalla

El OLED azul-amarillo tiene las filas 0 a 15 amarillas y las 16 a 63 azules:

- **Fila amarilla de arriba:** los nombres de las bandas; con recorte se enciende entera con "RECORTE".
- **Fila amarilla de abajo:** el nivel de cada banda en dB.
- **Zona azul, vista barras:** tres barras de 48 px con la línea de pico; marcas cada 10 dB a la izquierda.
- **Vista ajuste:** cuántos dB sube o baja cada banda respecto de una referencia, con una barra centrada en 0 dB (marcas cada 5 dB, hasta ±15 dB). Se usa con un tono fijo del generador: al entrar a la vista, el nivel de ese momento pasa a ser 0 dB, y al girar cada pote se lee cuánto realza o corta esa banda. Para tomar otra referencia, salir y volver a entrar (dos toques). "SAT" indica que la envolvente llegó a 3,3 V (bajar el generador); "---", que la señal es demasiado chica para medir.

Si la imagen sale corrida o con basura en un costado, el módulo tiene un SH1106 en lugar de un SSD1306: compilar con `make OLED=SH1106`.

## Telemetría

Una línea CSV por paquete, 50 por segundo. Sale por la USART1 (115200 bps, J8) y por el micro USB de la Blue Pill, que aparece en la PC como un puerto COM. Por la USART1 el encabezado con `#` se manda al arrancar; por el USB, cada vez que se abre el puerto:

```
t_ms,graves_mV,medios_mV,agudos_mV,graves_dB,medios_dB,agudos_dB,pico_g,pico_m,pico_a,clip,vista,fps,recortes,perdidos
```

`perdidos` cuenta paquetes que no entraron en la cola; tiene que quedar en 0.

## Compilar

En WSL (TeX Live no hace falta; sí `arm-none-eabi-gcc`):

```bash
make            # deja build/ecualizador.elf, .bin y .hex
make clean
```

## Grabar

**Con ST-Link** (lo más simple desde Windows): STM32CubeProgrammer → ST-LINK → Connect → abrir `build/ecualizador.hex` → Download.
Desde WSL con el ST-Link pasado por `usbipd`: `make flash`.

**Por el puerto serie (sin ST-Link):** con un adaptador USB-TTL de 3,3 V en J8 (GND, TX de la Blue Pill al RX del adaptador y viceversa):

1. Poné el jumper **BOOT0 en 1** y apretá RESET.
2. STM32CubeProgrammer → UART → el COM del adaptador → Connect → `build/ecualizador.hex` → Download.
   Desde WSL: `make flash-uart PORT=/dev/ttyUSB0`.
3. Volvé **BOOT0 a 0** y apretá RESET.

## Cómo probar

1. Al encender, el LED de la Blue Pill tiene que latir una vez por segundo. Si parpadea rápido y sin parar, hubo un desborde de pila; si parpadea lento, faltó memoria.
2. Abrí el puerto serie a 115200 (por ejemplo con PuTTY o el monitor de Arduino): tienen que llegar 50 líneas por segundo.
3. Sin señal, las barras quedan en −40 dB. Con música, se mueven según cada banda.
4. **Retardo del recorte (pide menos de 20 µs):** canal 1 del osciloscopio en la salida del comparador (U4 pin 1, OK; baja al recortar) o en PB12 (sube al recortar), canal 2 en PB13. Disparo en ese flanco del canal 1. La diferencia entre los dos flancos es el tiempo de atención de la interrupción.
5. El pulsador MODO cambia entre barras y ajuste con cada toque, apenas se aprieta. Si cambia solo, medí PB5 (J5 pin 8) con el pulsador suelto: tiene que dar 3,3 V.
6. **Ajuste:** con los potes al medio, poné el generador en el centro de una banda (50 Hz, 1 kHz o 10 kHz) con un nivel que deje la barra por la mitad. Entrá a la vista de ajuste: toma ese nivel como referencia ("REFERENCIA FIJADA"). Girá el pote de esa banda: los extremos tienen que dar cerca de +15 y −15 dB.
