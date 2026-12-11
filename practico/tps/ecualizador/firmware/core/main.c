/*
 * Ecualizador de 3 bandas con analizador de espectro - Blue Pill (STM32F103C8)
 * Electronica Aplicada II / Tecnicas Digitales II - UTN FRC 2026
 *
 * Tareas:
 *   vTaskAudioADC  prioridad 2  cada 20 ms: ADC por DMA, dB, pico -> cola
 *   vTaskUI        prioridad 1  bloqueada en la cola: OLED + telemetria UART
 * Interrupciones:
 *   EXTI15_10 (PB12)  comparador de recorte       prioridad NVIC 4
 *   DMA1_Channel1     fin de rafaga del ADC       prioridad NVIC 6
 *   EXTI9_5 (PB5)     pulsador MODO               prioridad NVIC 10
 *                     (solo avisa; la tarea de adquisicion confirma el
 *                      toque leyendo el nivel del pin cada 20 ms)
 *
 * SystemInit() (cmsis/system_stm32f1xx.c) deja el reloj en 72 MHz con el
 * cristal de 8 MHz; APB1 = 36 MHz, APB2 = 72 MHz.
 */
#include "app.h"
#include "board.h"
#include "entradas.h"

QueueHandle_t xQueueAudio;

volatile TickType_t g_clip_ultimo_tick;
volatile uint16_t   g_clip_eventos;
volatile uint8_t    g_vista = VISTA_BARRAS;
volatile uint8_t    g_btn_pendiente;

/* El startup llama a __libc_init_array, que necesita _init (no hay
 * constructores globales en este programa) */
void _init(void) { }

static void falla(uint32_t retardo)
{
    /* Parpadeo continuo del LED de la Blue Pill: rapido = pila desbordada,
     * lento = sin memoria */
    taskDISABLE_INTERRUPTS();
    for (;;) {
        GPIOC->ODR ^= (1u << LED_PIN);
        for (volatile uint32_t d = 0; d < retardo; d++) { }
    }
}

void vApplicationMallocFailedHook(void)
{
    falla(600000u);
}

void vApplicationStackOverflowHook(TaskHandle_t t, char *nombre)
{
    (void)t;
    (void)nombre;
    falla(100000u);
}

int main(void)
{
    /* Todos los bits de prioridad como prioridad de expropiacion (FreeRTOS) */
    NVIC_SetPriorityGrouping(3);

    entradas_init();

    xQueueAudio = xQueueCreate(COLA_LARGO, sizeof(AudioSpectrum_t));
    if (xQueueAudio == NULL) {
        vApplicationMallocFailedHook();
    }

    if (xTaskCreate(vTaskAudioADC, "AudioADC", 192, NULL, PRIO_AUDIO_ADC, NULL) != pdPASS ||
        xTaskCreate(vTaskUI,       "UI",       320, NULL, PRIO_UI,        NULL) != pdPASS) {
        vApplicationMallocFailedHook();
    }

    vTaskStartScheduler();
    for (;;) { }
}
