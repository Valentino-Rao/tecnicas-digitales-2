/*
 * entradas.c - Interrupciones externas: recorte y pulsador
 *
 * Recorte: sin recorte, la salida OK del comparador (U4 pin 1) esta en
 * +14 V y satura Q1 por D10/R37, asi que PB12 queda en 0 V. Con recorte OK
 * baja, Q1 se corta y R39 sube PB12 a 3,3 V: es activo en ALTO y la
 * interrupcion va por flanco ascendente.
 * La ISR (prioridad 4, la mas alta que permite FreeRTOS) sube PB13 en
 * cuanto entra, para medir con el osciloscopio el retardo entre la salida
 * del comparador y la atencion de la interrupcion, y guarda el momento.
 *
 * Pulsador MODO: pull-up externo R41 (10k) mas el interno de PB5 (~40k),
 * por si R41 no hace contacto, y antirrebote por hardware (C27, 1 ms).
 * La ISR no cambia nada: deshabilita su linea y avisa con g_btn_pendiente.
 * vTaskAudioADC lee el nivel del pin cada 20 ms y solo cuenta un toque si
 * sigue en bajo al menos 3 lecturas; un pico de ruido que dispare el flanco
 * se descarta. Despues vuelve a habilitar la interrupcion (boton_rearmar).
 */
#include "entradas.h"
#include "board.h"
#include "app.h"

void entradas_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPBEN | RCC_APB2ENR_IOPCEN | RCC_APB2ENR_AFIOEN;

    /* PB5: entrada con pull-up interno (CNF = 10, ODR5 = 1), en paralelo con R41 */
    GPIOB->CRL = (GPIOB->CRL & ~(0xFu << 20)) | (0x8u << 20);
    GPIOB->BSRR = (1u << BTN_PIN);
    /* PB12: entrada flotante (pull-up externo R39)
     * PB13: salida push-pull 50 MHz (0x3) */
    GPIOB->CRH = (GPIOB->CRH & ~((0xFu << 16) | (0xFu << 20))) |
                 (0x4u << 16) | (0x3u << 20);
    GPIOB->BRR = (1u << DBG_PIN);

    /* PC13: LED de la Blue Pill, salida push-pull 2 MHz, apagado (activo bajo) */
    GPIOC->CRH = (GPIOC->CRH & ~(0xFu << 20)) | (0x2u << 20);
    GPIOC->BSRR = (1u << LED_PIN);

    /* EXTI5 <- puerto B (EXTICR2, bits 7:4), EXTI12 <- puerto B (EXTICR4, bits 3:0) */
    AFIO->EXTICR[1] = (AFIO->EXTICR[1] & ~AFIO_EXTICR2_EXTI5)  | AFIO_EXTICR2_EXTI5_PB;
    AFIO->EXTICR[3] = (AFIO->EXTICR[3] & ~AFIO_EXTICR4_EXTI12) | AFIO_EXTICR4_EXTI12_PB;

    /* Recorte por flanco ascendente (PB12 sube al recortar);
     * pulsador por flanco descendente (PB5 baja al apretar) */
    EXTI->RTSR = (EXTI->RTSR & ~(1u << BTN_PIN)) | (1u << CLIP_PIN);
    EXTI->FTSR = (EXTI->FTSR & ~(1u << CLIP_PIN)) | (1u << BTN_PIN);
    EXTI->PR    = (1u << CLIP_PIN) | (1u << BTN_PIN);
    EXTI->IMR  |= (1u << CLIP_PIN) | (1u << BTN_PIN);

    NVIC_SetPriority(EXTI15_10_IRQn, 4);
    NVIC_SetPriority(EXTI9_5_IRQn, 10);
    NVIC_EnableIRQ(EXTI15_10_IRQn);
    NVIC_EnableIRQ(EXTI9_5_IRQn);
}

uint8_t boton_apretado(void)
{
    return (GPIOB->IDR & (1u << BTN_PIN)) ? 0u : 1u;
}

void boton_rearmar(void)
{
    EXTI->PR   = (1u << BTN_PIN);
    EXTI->IMR |= (1u << BTN_PIN);
}

uint8_t clip_activo(void)
{
    return (GPIOB->IDR & (1u << CLIP_PIN)) ? 1u : 0u;
}

void dbg_pin(uint8_t on)
{
    if (on) {
        GPIOB->BSRR = (1u << DBG_PIN);
    } else {
        GPIOB->BRR = (1u << DBG_PIN);
    }
}

void led_conmutar(void)
{
    GPIOC->ODR ^= (1u << LED_PIN);
}

/* Recorte (PB12) */
void EXTI15_10_IRQHandler(void)
{
    if (EXTI->PR & (1u << CLIP_PIN)) {
        GPIOB->BSRR = (1u << DBG_PIN);      /* primero: marca para el osciloscopio */
        EXTI->PR = (1u << CLIP_PIN);
        g_clip_ultimo_tick = xTaskGetTickCountFromISR();
        g_clip_eventos++;
    }
}

/* Pulsador MODO (PB5): solo avisa a la tarea (procesamiento diferido) */
void EXTI9_5_IRQHandler(void)
{
    if (EXTI->PR & (1u << BTN_PIN)) {
        EXTI->IMR &= ~(1u << BTN_PIN);      /* sin mas flancos hasta rearmar */
        EXTI->PR = (1u << BTN_PIN);
        g_btn_pendiente = 1u;
    }
}
