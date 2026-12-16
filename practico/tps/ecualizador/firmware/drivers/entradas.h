#ifndef ENTRADAS_H
#define ENTRADAS_H

#include <stdint.h>

void entradas_init(void);

uint8_t clip_activo(void);

uint8_t boton_apretado(void);
void boton_rearmar(void);

void dbg_pin(uint8_t on);
void led_conmutar(void);

#endif
