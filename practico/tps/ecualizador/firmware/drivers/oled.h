#ifndef OLED_H
#define OLED_H

#include <stdint.h>

#define OLED_ANCHO  128u
#define OLED_ALTO   64u

int  oled_init(void);
int  oled_ok(void);

void oled_limpiar(void);
void oled_pixel(uint8_t x, uint8_t y, uint8_t on);
void oled_rect_lleno(uint8_t x, uint8_t y, uint8_t w, uint8_t h, uint8_t on);
void oled_linea_h(uint8_t x, uint8_t y, uint8_t w);
uint8_t oled_texto(uint8_t x, uint8_t pagina, const char *s);
void oled_invertir_pagina(uint8_t pagina);

void oled_enviar(void);

#endif
