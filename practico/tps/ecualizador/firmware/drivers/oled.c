/*
 * oled.c - I2C1 por registros (modo rapido 400 kHz) y controlador SSD1306
 * (o SH1106) con un buffer de pantalla en RAM.
 *
 * Todas las esperas tienen tiempo maximo: si el OLED no esta conectado o el
 * bus se traba, el programa sigue andando (sin pantalla) y reintenta.
 */
#include "oled.h"
#include "board.h"
#include "font5x7.h"
#include "FreeRTOS.h"
#include "task.h"

#define TIMEOUT 20000u

static uint8_t s_fb[OLED_ANCHO * OLED_ALTO / 8];
static int     s_ok;
static TickType_t s_reintento;

/* ------------------------------------------------------------------ I2C */

static void i2c_liberar_bus(void)
{
    /* Si un esclavo quedo sosteniendo SDA en bajo, 9 pulsos de SCL lo
     * liberan. PB6/PB7 como salidas de drenaje abierto (0x6). */
    GPIOB->CRL = (GPIOB->CRL & ~(0xFFu << 24)) | (0x6u << 24) | (0x6u << 28);
    GPIOB->BSRR = (1u << 6) | (1u << 7);
    for (int i = 0; i < 9; i++) {
        GPIOB->BRR = (1u << 6);
        for (volatile int d = 0; d < 200; d++) { }
        GPIOB->BSRR = (1u << 6);
        for (volatile int d = 0; d < 200; d++) { }
    }
    /* Condicion de STOP a mano: SDA sube con SCL en alto */
    GPIOB->BRR = (1u << 7);
    for (volatile int d = 0; d < 200; d++) { }
    GPIOB->BSRR = (1u << 7);
}

static void i2c_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPBEN;
    RCC->APB1ENR |= RCC_APB1ENR_I2C1EN;

    i2c_liberar_bus();
    /* PB6/PB7 funcion alternativa, drenaje abierto, 50 MHz (0xF) */
    GPIOB->CRL = (GPIOB->CRL & ~(0xFFu << 24)) | (0xFu << 24) | (0xFu << 28);

    I2C1->CR1 = I2C_CR1_SWRST;
    I2C1->CR1 = 0;
    I2C1->CR2 = 36u;                       /* APB1 = 36 MHz */
    I2C1->CCR = I2C_CCR_FS | 30u;          /* 36 MHz / (3 * 30) = 400 kHz */
    I2C1->TRISE = 36u * 300u / 1000u + 1u; /* 300 ns maximo en modo rapido */
    I2C1->CR1 = I2C_CR1_PE;
}

static int esperar_sr1(uint32_t bit)
{
    uint32_t t = TIMEOUT;
    while (!(I2C1->SR1 & bit)) {
        if (I2C1->SR1 & (I2C_SR1_AF | I2C_SR1_BERR | I2C_SR1_ARLO)) {
            return -1;
        }
        if (--t == 0u) {
            return -1;
        }
    }
    return 0;
}

static void i2c_abortar(void)
{
    I2C1->CR1 |= I2C_CR1_STOP;
    I2C1->SR1 = 0;
    i2c_init();
}

/* Una transaccion: direccion, byte de control (0x00 comandos / 0x40 datos)
 * y 'len' bytes */
static int i2c_escribir(uint8_t ctrl, const uint8_t *d, uint32_t len)
{
    uint32_t t = TIMEOUT;
    while (I2C1->SR2 & I2C_SR2_BUSY) {
        if (--t == 0u) {
            i2c_abortar();
            return -1;
        }
    }

    I2C1->CR1 |= I2C_CR1_START;
    if (esperar_sr1(I2C_SR1_SB)) { i2c_abortar(); return -1; }
    I2C1->DR = (uint8_t)(OLED_I2C_ADDR << 1);
    if (esperar_sr1(I2C_SR1_ADDR)) { i2c_abortar(); return -1; }
    (void)I2C1->SR1;
    (void)I2C1->SR2;   /* leer SR1 y SR2 borra ADDR */

    if (esperar_sr1(I2C_SR1_TXE)) { i2c_abortar(); return -1; }
    I2C1->DR = ctrl;
    for (uint32_t i = 0; i < len; i++) {
        if (esperar_sr1(I2C_SR1_TXE)) { i2c_abortar(); return -1; }
        I2C1->DR = d[i];
    }
    if (esperar_sr1(I2C_SR1_BTF)) { i2c_abortar(); return -1; }
    I2C1->CR1 |= I2C_CR1_STOP;
    return 0;
}

/* ---------------------------------------------------------------- OLED */

static const uint8_t s_init_cmds[] = {
    0xAE,             /* display apagado */
    0xD5, 0x80,       /* oscilador */
    0xA8, 0x3F,       /* 64 filas */
    0xD3, 0x00,       /* sin corrimiento vertical */
    0x40,             /* linea de inicio 0 */
#ifdef OLED_SH1106
    0xAD, 0x8B,       /* bomba de carga (SH1106) */
#else
    0x8D, 0x14,       /* bomba de carga (SSD1306) */
    0x20, 0x00,       /* direccionamiento horizontal */
#endif
    0xA1,             /* columnas espejadas: el texto queda derecho */
    0xC8,             /* barrido de filas invertido */
    0xDA, 0x12,       /* pines COM */
    0x81, 0xCF,       /* contraste */
    0xD9, 0xF1,       /* precarga */
    0xDB, 0x40,       /* VCOMH */
    0xA4,             /* mostrar la RAM */
    0xA6,             /* normal (no invertido) */
    0xAF,             /* display encendido */
};

int oled_init(void)
{
    i2c_init();
    s_ok = (i2c_escribir(0x00, s_init_cmds, sizeof s_init_cmds) == 0);
    s_reintento = xTaskGetTickCount();
    oled_limpiar();
    oled_enviar();
    return s_ok;
}

int oled_ok(void)
{
    return s_ok;
}

void oled_enviar(void)
{
    if (!s_ok) {
        /* Reintentar el arranque una vez por segundo */
        if ((xTaskGetTickCount() - s_reintento) > pdMS_TO_TICKS(1000)) {
            s_reintento = xTaskGetTickCount();
            s_ok = (i2c_escribir(0x00, s_init_cmds, sizeof s_init_cmds) == 0);
        }
        if (!s_ok) {
            return;
        }
    }
#ifdef OLED_SH1106
    /* SH1106: 132 columnas, se escribe pagina por pagina desde la columna 2 */
    for (uint8_t p = 0; p < OLED_ALTO / 8u; p++) {
        uint8_t cmd[3] = { (uint8_t)(0xB0u | p), 0x02, 0x10 };
        if (i2c_escribir(0x00, cmd, 3) ||
            i2c_escribir(0x40, &s_fb[p * OLED_ANCHO], OLED_ANCHO)) {
            s_ok = 0;
            return;
        }
    }
#else
    static const uint8_t ventana[] = { 0x21, 0, OLED_ANCHO - 1, 0x22, 0, 7 };
    if (i2c_escribir(0x00, ventana, sizeof ventana) ||
        i2c_escribir(0x40, s_fb, sizeof s_fb)) {
        s_ok = 0;
    }
#endif
}

/* --------------------------------------------------------------- dibujo */

void oled_limpiar(void)
{
    for (uint32_t i = 0; i < sizeof s_fb; i++) {
        s_fb[i] = 0;
    }
}

void oled_pixel(uint8_t x, uint8_t y, uint8_t on)
{
    if (x >= OLED_ANCHO || y >= OLED_ALTO) {
        return;
    }
    uint8_t *b = &s_fb[(y / 8u) * OLED_ANCHO + x];
    if (on) {
        *b |= (uint8_t)(1u << (y & 7u));
    } else {
        *b &= (uint8_t)~(1u << (y & 7u));
    }
}

void oled_rect_lleno(uint8_t x, uint8_t y, uint8_t w, uint8_t h, uint8_t on)
{
    for (uint8_t j = 0; j < h; j++) {
        for (uint8_t i = 0; i < w; i++) {
            oled_pixel((uint8_t)(x + i), (uint8_t)(y + j), on);
        }
    }
}

void oled_linea_h(uint8_t x, uint8_t y, uint8_t w)
{
    oled_rect_lleno(x, y, w, 1, 1);
}

uint8_t oled_texto(uint8_t x, uint8_t pagina, const char *s)
{
    if (pagina >= OLED_ALTO / 8u) {
        return x;
    }
    while (*s && x + 5u < OLED_ANCHO) {
        char c = *s++;
        if (c >= 'a' && c <= 'z') {
            c = (char)(c - 'a' + 'A');
        }
        if (c < FONT_PRIMERO || c > FONT_ULTIMO) {
            c = '?';
        }
        const uint8_t *g = font5x7[c - FONT_PRIMERO];
        for (uint8_t i = 0; i < 5u; i++) {
            s_fb[pagina * OLED_ANCHO + x + i] = g[i];
        }
        s_fb[pagina * OLED_ANCHO + x + 5u] = 0;
        x = (uint8_t)(x + 6u);
    }
    return x;
}

void oled_invertir_pagina(uint8_t pagina)
{
    if (pagina >= OLED_ALTO / 8u) {
        return;
    }
    for (uint8_t i = 0; i < OLED_ANCHO; i++) {
        s_fb[pagina * OLED_ANCHO + i] ^= 0xFFu;
    }
}
