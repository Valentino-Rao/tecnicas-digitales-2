/*
 * task_ui.c - vTaskUI (prioridad 1): pantalla OLED y telemetria UART
 *
 * Se bloquea en xQueueReceive. Por cada paquete manda una linea de
 * telemetria; despues vacia lo que haya quedado en la cola (asi no se
 * pierde ningun paquete aunque el dibujo tarde mas de 20 ms) y dibuja el
 * ultimo. Enviar la pantalla tarda ~23 ms a 400 kHz: da unos 40 cuadros
 * por segundo, por encima de los 25 que pide el anteproyecto.
 *
 * Pantalla (modulo azul-amarillo: filas 0..15 amarillas, 16..63 azules):
 *   - Vista BARRAS: arriba los nombres y los dB de cada banda; abajo las
 *     3 barras de 48 px con la linea de pico.
 *   - Vista AJUSTE: cuantos dB sube o baja cada banda respecto de una
 *     referencia. Al entrar a la vista, el nivel de ese momento pasa a ser
 *     la referencia (0 dB): con un tono fijo del generador y los potes al
 *     medio, despues se lee cuanto realza o corta cada pote (el diseno da
 *     de -15 a +15 dB). Para tomar otra referencia: salir y volver a entrar.
 *   - Con recorte, la primera fila se enciende con "RECORTE".
 *
 * Telemetria (115200 8N1), una linea CSV por paquete (50 por segundo):
 *   t_ms,graves_mV,medios_mV,agudos_mV,graves_dB,medios_dB,agudos_dB,
 *   pico_g,pico_m,pico_a,clip,vista,fps,recortes,perdidos
 */
#include "app.h"
#include "oled.h"
#include "uart_dma.h"
#include "entradas.h"

#define AJ_PX_POR_DB    4       /* barra de ajuste: 4 px por dB, +-15 dB */
#define AJ_MINIMO_MV    20u     /* por debajo, la envolvente es ruido     */
#define AJ_SATURA_MV    3200u   /* el ADC y el clamp llegan a 3,3 V        */
#define AJ_AVISO_MS     1500u

static uint16_t s_fps;
static uint32_t s_nivel[N_BANDAS];  /* envolvente filtrada, mV en Q8        */
static uint32_t s_ref[N_BANDAS];    /* referencia del ajuste (0: sin fijar) */
static uint32_t s_aviso_hasta;      /* "REFERENCIA FIJADA" hasta este t_ms */

/* ------------------------------------------------------------ texto */

/* Entero con signo a texto; devuelve la cantidad de caracteres */
static uint32_t itoa_s(int32_t v, char *out)
{
    char tmp[12];
    uint32_t n = 0, k = 0;
    uint32_t u = (v < 0) ? (uint32_t)(-v) : (uint32_t)v;
    do {
        tmp[n++] = (char)('0' + u % 10u);
        u /= 10u;
    } while (u);
    if (v < 0) {
        out[k++] = '-';
    }
    while (n) {
        out[k++] = tmp[--n];
    }
    out[k] = '\0';
    return k;
}

static uint32_t agregar_num(char *buf, uint32_t pos, int32_t v)
{
    pos += itoa_s(v, &buf[pos]);
    buf[pos++] = ',';
    return pos;
}

/* -------------------------------------------------------- telemetria */

static void telemetria(const AudioSpectrum_t *p)
{
    char l[128];
    uint32_t n = 0;
    n = agregar_num(l, n, (int32_t)p->t_ms);
    for (uint32_t b = 0; b < N_BANDAS; b++) n = agregar_num(l, n, p->mv[b]);
    for (uint32_t b = 0; b < N_BANDAS; b++) n = agregar_num(l, n, nivel_a_db(p->bar_lvl[b]));
    for (uint32_t b = 0; b < N_BANDAS; b++) n = agregar_num(l, n, p->peak_lvl[b]);
    n = agregar_num(l, n, p->clip_flag);
    n = agregar_num(l, n, p->view_mode);
    n = agregar_num(l, n, s_fps);
    n = agregar_num(l, n, p->clip_eventos);
    n += itoa_s(p->perdidos, &l[n]);
    l[n++] = '\r';
    l[n++] = '\n';
    uart_dma_enviar(l, n);
}

/* --------------------------------------------------------------- dB */

/* log2(x) en Q16, x > 0, sin punto flotante (el M3 no tiene FPU) */
static int32_t log2_q16(uint32_t x)
{
    int32_t n = 31 - __builtin_clz(x);
    uint32_t y = (n >= 16) ? (x >> (n - 16)) : (x << (16 - n));   /* [1, 2) en Q16 */
    int32_t r = n << 16;
    for (int32_t i = 15; i >= 0; i--) {
        y = (uint32_t)(((uint64_t)y * y) >> 16);
        if (y >= (2u << 16)) {
            y >>= 1;
            r |= (1 << i);
        }
    }
    return r;
}

/* 20*log10(a/b) en decimas de dB: 20*log10(2) = 6,0206 dB por octava */
static int32_t db_x10(uint32_t a, uint32_t b)
{
    int64_t d = (int64_t)(log2_q16(a) - log2_q16(b)) * 60206;
    int32_t v = (int32_t)(d >> 16);             /* decimas de dB x 1000 */
    return (v >= 0) ? (v + 500) / 1000 : (v - 500) / 1000;
}

/* Decimas de dB a texto: "+11.8" */
static void db_a_texto(int32_t dx10, char *out)
{
    uint32_t k = 0;
    out[k++] = (dx10 < 0) ? '-' : '+';
    uint32_t a = (uint32_t)((dx10 < 0) ? -dx10 : dx10);
    k += itoa_s((int32_t)(a / 10u), &out[k]);
    out[k++] = '.';
    out[k++] = (char)('0' + a % 10u);
    out[k] = '\0';
}

/* ------------------------------------------------------------ dibujo */

static const char *const s_nombre[N_BANDAS] = { "GRAVES", "MEDIOS", "AGUDOS" };

/* Columnas de 42 px: 0..41, 43..84, 86..127 */
static uint8_t col_x(uint32_t b)
{
    return (uint8_t)(b * 43u);
}

static void texto_centrado(uint32_t b, uint8_t pagina, const char *s)
{
    uint32_t len = 0;
    while (s[len]) len++;
    uint32_t w = len * 6u - 1u;
    uint8_t x = (uint8_t)(col_x(b) + (42u - w) / 2u);
    oled_texto(x, pagina, s);
}

static void encabezado(const AudioSpectrum_t *p)
{
    char t[8];
    if (p->clip_flag) {
        oled_texto(43, 0, "RECORTE");
        oled_invertir_pagina(0);
    } else if (p->view_mode == VISTA_BARRAS) {
        for (uint32_t b = 0; b < N_BANDAS; b++) {
            texto_centrado(b, 0, s_nombre[b]);
        }
    } else {
        oled_texto(0, 0, "AJUSTE");
    }

    if (p->view_mode == VISTA_AJUSTE) {
        if (p->t_ms < s_aviso_hasta) {
            oled_texto(0, 1, "REFERENCIA FIJADA");
        } else {
            oled_texto(0, 1, "DB CONTRA LA REF");
        }
        return;
    }

    /* Fila 1: dB de cada banda */
    for (uint32_t b = 0; b < N_BANDAS; b++) {
        uint32_t n = itoa_s(nivel_a_db(p->bar_lvl[b]), t);
        t[n++] = 'D';
        t[n++] = 'B';
        t[n] = '\0';
        texto_centrado(b, 1, t);
    }
}

static void vista_barras(const AudioSpectrum_t *p)
{
    const uint8_t base = OLED_ALTO - 1u;        /* fila 63 */
    for (uint32_t b = 0; b < N_BANDAS; b++) {
        uint8_t x = (uint8_t)(col_x(b) + 6u);
        uint8_t h = p->bar_lvl[b];
        if (h) {
            oled_rect_lleno(x, (uint8_t)(base + 1u - h), 30, h, 1);
        }
        /* linea de pico (2 px de alto) */
        uint8_t pk = p->peak_lvl[b];
        if (pk) {
            uint8_t y = (uint8_t)(base + 1u - pk);
            oled_linea_h(x, y, 30);
            if (y > 16u) {
                oled_linea_h(x, (uint8_t)(y - 1u), 30);
            }
        }
    }
    /* marcas de escala cada 10 dB (12 px) en el borde izquierdo */
    for (uint8_t k = 0; k <= 4u; k++) {
        oled_linea_h(0, (uint8_t)(base - k * 12u + (k ? 1u : 0u)), 3);
    }
}

static void vista_ajuste(const AudioSpectrum_t *p)
{
    /* Una franja de 16 px por banda: nombre y valor arriba, barra abajo
     * centrada en 0 dB (x = 64), con marcas cada 5 dB */
    for (uint32_t b = 0; b < N_BANDAS; b++) {
        uint8_t pagina = (uint8_t)(2u + 2u * b);
        uint8_t y0 = (uint8_t)(16u + 16u * b);
        char t[10];
        int32_t dx10 = 0;
        uint8_t valido = 0;

        oled_texto(0, pagina, s_nombre[b]);

        if (p->mv[b] >= AJ_SATURA_MV) {
            oled_texto(110, pagina, "SAT");
        } else if (s_ref[b] == 0u) {
            oled_texto(86, pagina, "SIN REF");
        } else if ((s_nivel[b] >> 8) < AJ_MINIMO_MV || (s_ref[b] >> 8) < AJ_MINIMO_MV) {
            oled_texto(110, pagina, "---");
        } else {
            dx10 = db_x10(s_nivel[b], s_ref[b]);
            valido = 1;
            db_a_texto(dx10, t);
            uint32_t n = 0;
            while (t[n]) n++;
            uint8_t x = (uint8_t)(128u - (n + 3u) * 6u);
            x = oled_texto(x, pagina, t);
            oled_texto((uint8_t)(x + 6u), pagina, "DB");
        }

        /* escala: marca de 0 dB alta y marcas chicas cada 5 dB */
        uint8_t yb = (uint8_t)(y0 + 10u);
        for (uint8_t j = 0; j < 6u; j++) {
            oled_pixel(64, (uint8_t)(yb - 1u + j), 1);
        }
        for (int32_t k = -3; k <= 3; k++) {
            if (k != 0) {
                oled_pixel((uint8_t)(64 + k * 5 * AJ_PX_POR_DB), (uint8_t)(yb + 4u), 1);
            }
        }
        if (valido) {
            int32_t largo = (dx10 * AJ_PX_POR_DB) / 10;
            if (largo > 63) largo = 63;
            if (largo < -64) largo = -64;
            if (largo > 0) {
                oled_rect_lleno(65, yb, (uint8_t)largo, 3, 1);
            } else if (largo < 0) {
                oled_rect_lleno((uint8_t)(64 + largo), yb, (uint8_t)(-largo), 3, 1);
            }
        }
    }
}

static void dibujar(const AudioSpectrum_t *p)
{
    oled_limpiar();
    encabezado(p);
    if (p->view_mode == VISTA_BARRAS) {
        vista_barras(p);
    } else {
        vista_ajuste(p);
    }
    oled_enviar();
}

/* ------------------------------------------------------------- tarea */

static void procesar(const AudioSpectrum_t *p)
{
    /* Envolvente filtrada para el ajuste: promedio exponencial de 8
     * paquetes (~160 ms), asi el valor en dB no salta */
    for (uint32_t b = 0; b < N_BANDAS; b++) {
        int32_t x = (int32_t)((uint32_t)p->mv[b] << 8);
        s_nivel[b] = (uint32_t)((int32_t)s_nivel[b] + (x - (int32_t)s_nivel[b]) / 8);
    }

    /* Al entrar a la vista de ajuste, el nivel actual pasa a ser 0 dB.
     * Para tomar otra referencia: salir y volver a entrar. */
    if (p->evento == BTN_TOQUE && p->view_mode == VISTA_AJUSTE) {
        for (uint32_t b = 0; b < N_BANDAS; b++) {
            s_ref[b] = (s_nivel[b] != 0u) ? s_nivel[b] : 1u;
        }
        s_aviso_hasta = p->t_ms + AJ_AVISO_MS;
    }

    telemetria(p);
}

void vTaskUI(void *arg)
{
    (void)arg;
    AudioSpectrum_t pkt;
    uint16_t cuadros = 0;
    TickType_t t_fps;

    uart_dma_init();
    static const char cab[] =
        "# Ecualizador EA2-TD2\r\n"
        "# t_ms,graves_mV,medios_mV,agudos_mV,graves_dB,medios_dB,agudos_dB,"
        "pico_g,pico_m,pico_a,clip,vista,fps,recortes,perdidos\r\n";
    uart_dma_enviar(cab, sizeof cab - 1u);

    vTaskDelay(pdMS_TO_TICKS(100));   /* el OLED necesita un momento al encender */
    oled_init();
    t_fps = xTaskGetTickCount();

    for (;;) {
        xQueueReceive(xQueueAudio, &pkt, portMAX_DELAY);
        procesar(&pkt);
        while (xQueueReceive(xQueueAudio, &pkt, 0) == pdTRUE) {
            procesar(&pkt);
        }

        dibujar(&pkt);
        cuadros++;

        if ((xTaskGetTickCount() - t_fps) >= pdMS_TO_TICKS(1000)) {
            t_fps += pdMS_TO_TICKS(1000);
            s_fps = cuadros;
            cuadros = 0;
            led_conmutar();   /* el LED de la Blue Pill late 1 vez por segundo */
        }
    }
}
