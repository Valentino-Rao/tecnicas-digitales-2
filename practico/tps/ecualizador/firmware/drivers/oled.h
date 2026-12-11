#ifndef OLED_H
#define OLED_H

#include <stdint.h>

/*
 * OLED 0,96" 128x64 por I2C1 (PB6 SCL, PB7 SDA) a 400 kHz.
 * El modulo azul-amarillo tiene las filas 0..15 en amarillo y 16..63 en azul.
 *
 * Por defecto es controlador SSD1306. Si la imagen sale corrida 2 pixeles o
 * con basura a un costado, el modulo es SH1106: compilar con
 *   make OLED=SH1106
 */
#define OLED_ANCHO  128u
#define OLED_ALTO   64u

/* Devuelve 1 si el display respondio */
int  oled_init(void);
int  oled_ok(void);

/* Dibujo sobre el buffer en RAM */
void oled_limpiar(void);
void oled_pixel(uint8_t x, uint8_t y, uint8_t on);
void oled_rect_lleno(uint8_t x, uint8_t y, uint8_t w, uint8_t h, uint8_t on);
void oled_linea_h(uint8_t x, uint8_t y, uint8_t w);
/* Texto 5x7 en una fila de 8 px (pagina 0..7); devuelve el x final */
uint8_t oled_texto(uint8_t x, uint8_t pagina, const char *s);
/* Invierte una pagina entera (texto claro sobre fondo encendido) */
void oled_invertir_pagina(uint8_t pagina);

/* Manda el buffer completo al display (~23 ms a 400 kHz).
 * Si el display no responde, reintenta el arranque cada tanto. */
void oled_enviar(void);

#endif
