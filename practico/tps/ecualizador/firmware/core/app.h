#ifndef APP_H
#define APP_H

#include <stdint.h>
#include "FreeRTOS.h"
#include "task.h"
#include "queue.h"

#define N_BANDAS            3u
#define BAR_MAX_PX          48u
#define DB_RANGO            40

#define PERIODO_ADC_MS      20u
#define CLIP_HOLD_MS        300u
#define COLA_LARGO          8u

#define PRIO_AUDIO_ADC      2u
#define PRIO_UI             1u

#define VISTA_BARRAS        0u
#define VISTA_AJUSTE        1u

#define BTN_MIN_CICLOS      3u
#define BTN_NADA            0u
#define BTN_TOQUE           1u

typedef struct {
    uint8_t  bar_lvl[N_BANDAS];
    uint8_t  peak_lvl[N_BANDAS];
    uint8_t  clip_flag;
    uint8_t  view_mode;
    uint8_t  evento;
    uint16_t mv[N_BANDAS];
    uint32_t t_ms;
    uint16_t clip_eventos;
    uint16_t perdidos;
} AudioSpectrum_t;

extern QueueHandle_t xQueueAudio;

extern volatile TickType_t g_clip_ultimo_tick;
extern volatile uint16_t   g_clip_eventos;
extern volatile uint8_t    g_vista;
extern volatile uint8_t    g_btn_pendiente;

void vTaskAudioADC(void *arg);
void vTaskUI(void *arg);

static inline int8_t nivel_a_db(uint8_t lvl)
{
    return (int8_t)(((int)lvl * DB_RANGO + BAR_MAX_PX / 2) / BAR_MAX_PX - DB_RANGO);
}

#endif
