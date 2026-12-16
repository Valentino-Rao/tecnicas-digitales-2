#include "app.h"
#include "board.h"
#include "entradas.h"

QueueHandle_t xQueueAudio;

volatile TickType_t g_clip_ultimo_tick;
volatile uint16_t   g_clip_eventos;
volatile uint8_t    g_vista = VISTA_BARRAS;
volatile uint8_t    g_btn_pendiente;

void _init(void) { }

static void falla(uint32_t retardo)
{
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
