/*
 * app.h - Datos compartidos entre tareas
 */
#ifndef APP_H
#define APP_H

#include <stdint.h>
#include "FreeRTOS.h"
#include "task.h"
#include "queue.h"

#define N_BANDAS            3u
#define BAR_MAX_PX          48u     /* alto de la zona azul del OLED */
#define DB_RANGO            40      /* la barra cubre de -40 dBFS a 0 dBFS */

#define PERIODO_ADC_MS      20u     /* 50 Hz */
#define CLIP_HOLD_MS        300u    /* el aviso de recorte queda visible */
#define COLA_LARGO          8u

/* Prioridades (configMAX_PRIORITIES = 5) */
#define PRIO_AUDIO_ADC      2u
#define PRIO_UI             1u

/* Modos de pantalla (un toque corto del pulsador alterna) */
#define VISTA_BARRAS        0u
#define VISTA_AJUSTE        1u

/* Pulsador: se lee cada 20 ms en vTaskAudioADC */
#define BTN_MIN_CICLOS      3u      /* >= 3 lecturas en bajo (40-60 ms): toque */
#define BTN_LARGO_CICLOS    50u     /* 1 s apretado: pulsacion larga           */
#define BTN_NADA            0u
#define BTN_CORTO           1u
#define BTN_LARGO           2u

/* Paquete que viaja por xQueueAudio (el del anteproyecto, con los
 * milivolts, la marca de tiempo y los contadores agregados para la
 * telemetria) */
typedef struct {
    uint8_t  bar_lvl[N_BANDAS];     /* 0..48 px: graves, medios, agudos   */
    uint8_t  peak_lvl[N_BANDAS];    /* retencion de pico, cae 1 px/ciclo   */
    uint8_t  clip_flag;             /* 1: recorte (>2 W), 0: normal         */
    uint8_t  view_mode;             /* 0: barras, 1: ajuste                 */
    uint8_t  evento;                /* BTN_LARGO: fijar la referencia       */
    uint16_t mv[N_BANDAS];          /* tension de cada envolvente, en mV    */
    uint32_t t_ms;                  /* momento de la muestra                */
    uint16_t clip_eventos;          /* recortes detectados desde el arranque*/
    uint16_t perdidos;              /* paquetes que no entraron en la cola  */
} AudioSpectrum_t;

extern QueueHandle_t xQueueAudio;

/* Estado que escriben las ISR */
extern volatile TickType_t g_clip_ultimo_tick;
extern volatile uint16_t   g_clip_eventos;
extern volatile uint8_t    g_vista;
extern volatile uint8_t    g_btn_pendiente;

void vTaskAudioADC(void *arg);
void vTaskUI(void *arg);

/* dB enteros (-40..0) a partir del nivel de barra */
static inline int8_t nivel_a_db(uint8_t lvl)
{
    return (int8_t)(((int)lvl * DB_RANGO + BAR_MAX_PX / 2) / BAR_MAX_PX - DB_RANGO);
}

#endif
