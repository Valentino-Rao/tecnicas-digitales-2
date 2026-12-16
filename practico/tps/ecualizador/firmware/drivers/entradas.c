#include "entradas.h"
#include "board.h"
#include "app.h"

void entradas_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPBEN | RCC_APB2ENR_IOPCEN | RCC_APB2ENR_AFIOEN;

    GPIOB->CRL = (GPIOB->CRL & ~(0xFu << 20)) | (0x8u << 20);
    GPIOB->BSRR = (1u << BTN_PIN);
    GPIOB->CRH = (GPIOB->CRH & ~((0xFu << 16) | (0xFu << 20))) |
                 (0x4u << 16) | (0x3u << 20);
    GPIOB->BRR = (1u << DBG_PIN);

    GPIOC->CRH = (GPIOC->CRH & ~(0xFu << 20)) | (0x2u << 20);
    GPIOC->BSRR = (1u << LED_PIN);

    AFIO->EXTICR[1] = (AFIO->EXTICR[1] & ~AFIO_EXTICR2_EXTI5)  | AFIO_EXTICR2_EXTI5_PB;
    AFIO->EXTICR[3] = (AFIO->EXTICR[3] & ~AFIO_EXTICR4_EXTI12) | AFIO_EXTICR4_EXTI12_PB;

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

void EXTI15_10_IRQHandler(void)
{
    if (EXTI->PR & (1u << CLIP_PIN)) {
        GPIOB->BSRR = (1u << DBG_PIN);
        EXTI->PR = (1u << CLIP_PIN);
        g_clip_ultimo_tick = xTaskGetTickCountFromISR();
        g_clip_eventos++;
    }
}

void EXTI9_5_IRQHandler(void)
{
    if (EXTI->PR & (1u << BTN_PIN)) {
        EXTI->IMR &= ~(1u << BTN_PIN);
        EXTI->PR = (1u << BTN_PIN);
        g_btn_pendiente = 1u;
    }
}
