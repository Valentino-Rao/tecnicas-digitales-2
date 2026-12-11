#ifndef ENTRADAS_H
#define ENTRADAS_H

#include <stdint.h>

/* EXTI12 (PB12, recorte, flanco ascendente) y EXTI5 (PB5, pulsador MODO,
 * flanco descendente); LED PC13 y salida de depuracion PB13 */
void entradas_init(void);

/* 1 mientras el comparador de recorte esta disparado (PB12 en alto) */
uint8_t clip_activo(void);

/* Pulsador MODO: 1 mientras esta apretado (PB5 en bajo) */
uint8_t boton_apretado(void);
/* Vuelve a habilitar la interrupcion del pulsador (la ISR la deshabilita) */
void boton_rearmar(void);

void dbg_pin(uint8_t on);
void led_conmutar(void);

#endif
