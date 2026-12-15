/*
 * task_audio_adc.c - vTaskAudioADC (prioridad 2, periodo 20 ms)
 *
 * Cada 20 ms exactos (vTaskDelayUntil):
 *   1. dispara una rafaga del ADC por DMA y se bloquea hasta que termina;
 *   2. promedia las 16 lecturas de cada envolvente;
 *   3. pasa cada nivel a una escala logaritmica de 0..48 px (-40..0 dBFS);
 *   4. actualiza la retencion de pico (cae 1 px por ciclo);
 *   5. lee el pulsador (si la ISR aviso un flanco): a la tercera lectura
 *      seguida en bajo es un toque y cambia de vista; si no, fue ruido;
 *   6. arma el paquete y lo manda a xQueueAudio sin bloquearse.
 */
#include "app.h"
#include "board.h"
#include "adc_dma.h"
#include "entradas.h"

/* Umbrales en cuentas del ADC para cada pixel de la barra: el escalon k
 * corresponde a (k * 40 / 48 - 40) dBFS, con 0 dBFS = 4095 = 3,3 V.
 * Calculados con round(4095 * 10^((k*40/48 - 40)/20)), k = 1..48. */
static const uint16_t s_umbral[BAR_MAX_PX] = {
      45,   50,   55,   60,   66,   73,   80,   88,   97,  107,  118,  129,
     143,  157,  173,  190,  209,  230,  253,  279,  307,  338,  372,  410,
     451,  496,  546,  601,  662,  728,  802,  882,  971, 1069, 1176, 1295,
    1425, 1569, 1727, 1901, 2092, 2303, 2535, 2790, 3071, 3380, 3720, 4095,
};

static uint8_t cuentas_a_px(uint16_t c)
{
    /* Busqueda binaria: cantidad de umbrales superados */
    uint8_t lo = 0, hi = BAR_MAX_PX;
    while (lo < hi) {
        uint8_t m = (uint8_t)((lo + hi) / 2u);
        if (c >= s_umbral[m]) {
            lo = (uint8_t)(m + 1u);
        } else {
            hi = m;
        }
    }
    return lo;
}

/* Pulsador: cuenta las lecturas en bajo desde que la ISR aviso. A la
 * tercera seguida cambia de vista en el momento, sin esperar a que lo
 * suelten; mantenerlo apretado no hace nada mas. Recien cuando lo sueltan
 * vuelve a habilitar la interrupcion.
 * Devuelve BTN_TOQUE si cambio de vista. */
static uint8_t leer_pulsador(void)
{
    static uint8_t ciclos;
    uint8_t ev = BTN_NADA;

    if (!g_btn_pendiente) {
        return BTN_NADA;
    }
    if (boton_apretado()) {
        if (ciclos < 255u) {
            ciclos++;
        }
        if (ciclos == BTN_MIN_CICLOS) {
            ev = BTN_TOQUE;
            g_vista = (g_vista == VISTA_BARRAS) ? VISTA_AJUSTE : VISTA_BARRAS;
        }
    } else {
        /* suelto: si fueron menos de 3 lecturas en bajo, fue ruido */
        ciclos = 0;
        g_btn_pendiente = 0;
        boton_rearmar();
    }
    return ev;
}

void vTaskAudioADC(void *arg)
{
    (void)arg;
    AudioSpectrum_t pkt = {0};
    uint8_t  pico[N_BANDAS] = {0};
    uint16_t perdidos = 0;
    uint8_t  evento = BTN_NADA;
    uint16_t prom[ADC_N_CANALES];

    adc_dma_init();
    TickType_t ultimo = xTaskGetTickCount();

    for (;;) {
        vTaskDelayUntil(&ultimo, pdMS_TO_TICKS(PERIODO_ADC_MS));

        adc_dma_iniciar(xTaskGetCurrentTaskHandle());
        if (ulTaskNotifyTake(pdTRUE, pdMS_TO_TICKS(5)) == 0u) {
            continue;   /* el DMA no termino: se saltea este ciclo */
        }
        adc_dma_promedios(prom);

        for (uint32_t b = 0; b < N_BANDAS; b++) {
            uint8_t px = cuentas_a_px(prom[b]);
            pkt.bar_lvl[b] = px;
            pkt.mv[b] = (uint16_t)(((uint32_t)prom[b] * 3300u + 2047u) / 4095u);

            if (px >= pico[b]) {
                pico[b] = px;
            } else if (pico[b] > 0u) {
                pico[b]--;
            }
            pkt.peak_lvl[b] = pico[b];
        }

        /* Recorte: el comparador sigue disparado, o lo estuvo hace poco */
        TickType_t ahora = xTaskGetTickCount();
        uint8_t activo = clip_activo();
        pkt.clip_flag = (activo ||
                         (g_clip_eventos != 0u &&
                          (ahora - g_clip_ultimo_tick) < pdMS_TO_TICKS(CLIP_HOLD_MS)))
                        ? 1u : 0u;
        if (!activo) {
            dbg_pin(0);   /* baja la marca de depuracion que subio la ISR */
        }

        uint8_t ev = leer_pulsador();
        if (ev != BTN_NADA) {
            evento = ev;                    /* queda hasta que entre en la cola */
        }

        pkt.view_mode    = g_vista;
        pkt.evento       = evento;
        pkt.t_ms         = (uint32_t)ahora * portTICK_PERIOD_MS;
        pkt.clip_eventos = g_clip_eventos;
        pkt.perdidos     = perdidos;

        if (xQueueSend(xQueueAudio, &pkt, 0) != pdPASS) {
            perdidos++;
        } else {
            evento = BTN_NADA;
        }
    }
}
