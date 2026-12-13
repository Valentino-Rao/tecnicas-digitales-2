# Técnicas Digitales II

Material de la materia **Técnicas Digitales II** de Ingeniería Electrónica, UTN – Facultad Regional Córdoba, cursada 2026 (curso 4R2).
Están las consignas, el código y los informes de los trabajos prácticos, el proyecto final, parciales de años anteriores, filminas y resúmenes, para quien la curse después.

## Trabajos prácticos

| TP | Tema | Carpeta |
| :--- | :--- | :--- |
| 1 | Programación de la BluePill (STM32F103) con la toolchain GNU ARM | [`tp1`](practico/tps/tp1) |
| 2 | Programación bare-metal: GPIO, interrupciones, timers y ADC | [`tp2`](practico/tps/tp2) |
| 3 | Primer proyecto con CMSIS y FreeRTOS | [`tp3`](practico/tps/tp3) |
| 4 | Programación con FreeRTOS: tareas y planificación | [`tp4`](practico/tps/tp4) |
| 5 | Unidad procesadora en RTL con SystemVerilog (ALU, registros, diseño modular) | [`tp5`](practico/tps/tp5) |
| 6 | Programación en assembler de ARM (simulador VisUAL) | [`tp6`](practico/tps/tp6) |
| 7 | Adaptación de señales y conversores ADC | [`tp7`](practico/tps/tp7) |
| 8 | Procesador ARM single-cycle en SystemVerilog | [`tp8`](practico/tps/tp8) |
| Proyecto | Ecualizador de 3 bandas: firmware del STM32 con vúmetro en OLED, placa e informe | [`ecualizador`](practico/tps/ecualizador) |

Cada carpeta tiene la consigna, el código (C con `Makefile`, o SystemVerilog) y el informe (`.pdf` + `.zip` con las fuentes LaTeX) cuando lo hubo.
Para compilar el código de los TP de la BluePill hacen falta `arm-none-eabi-gcc` y los paquetes CMSIS que están en [`practico/`](practico).

## Teoría

| Unidad | Carpeta |
| :--- | :--- |
| 1 · Introducción | [`u1_introduccion`](teorico/u1_introduccion) |
| 2 · Arquitectura ARM Cortex-M | [`u2_arquitectura_arm`](teorico/u2_arquitectura_arm) |
| 3 · Interrupciones y NVIC | [`u3_nvic`](teorico/u3_nvic) |
| 4 · UART | [`u4_uart`](teorico/u4_uart) |
| 5 · SPI | [`u5_spi`](teorico/u5_spi) |
| 6 · I2C | [`u6_i2c`](teorico/u6_i2c) |
| 7 · Configuración de periféricos | [`u7_configuracion_perifericos`](teorico/u7_configuracion_perifericos) |
| 8 · Sistemas operativos de tiempo real | [`u8_rtos`](teorico/u8_rtos) |
| 9 · Diseño de CPU con HDL | [`u9_cpu_vhdl`](teorico/u9_cpu_vhdl) |
| 10 · Assembler ARM | [`u10_assembler`](teorico/u10_assembler) |
| 11 · Conversores ADC | [`u11_adc`](teorico/u11_adc) |

## Parciales y resúmenes

- [`parciales/parcial_1`](parciales/parcial_1) y [`parciales/parcial_2`](parciales/parcial_2): parciales prácticos y teóricos de 2018 a 2026, cuestionarios de repaso, el recuperatorio del segundo parcial con su solucionario y guías de estudio.
- [`resumenes/`](resumenes): hojas de referencia de registros CMSIS, assembler ARM, FreeRTOS y Verilog, y resúmenes para cada parcial.

## Organización

```
practico/tps/   un TP por carpeta: consigna, código e informe (.pdf + .zip)
practico/       paquetes CMSIS, ejemplo de FreeRTOS de la cátedra y guías
teorico/        filminas por unidad y notas de clase
parciales/      parciales anteriores, cuestionarios y guías
resumenes/      hojas de referencia y resúmenes
```

Los `.xopp` son notas a mano hechas en [Xournal++](https://xournalpp.github.io/) sobre el PDF del mismo nombre.
Las filminas, consignas y parciales son de la cátedra; el código, los informes, las notas y los resúmenes son nuestros.
Los libros y hojas de datos de referencia no están en el repo: se consiguen en los sitios de los autores y fabricantes.
