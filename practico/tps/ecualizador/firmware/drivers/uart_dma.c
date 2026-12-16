#include "uart_dma.h"
#include "board.h"
#include "FreeRTOS.h"
#include "task.h"

#define BUF_LARGO 128u

static char s_buf[BUF_LARGO];

void uart_dma_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPAEN | RCC_APB2ENR_USART1EN;
    RCC->AHBENR  |= RCC_AHBENR_DMA1EN;

    GPIOA->CRH = (GPIOA->CRH & ~(0xFFu << 4)) | (0xBu << 4) | (0x4u << 8);

    USART1->BRR = 0x0271u;
    USART1->CR3 = USART_CR3_DMAT;
    USART1->CR1 = USART_CR1_UE | USART_CR1_TE | USART_CR1_RE;

    DMA1_Channel4->CPAR = (uint32_t)&USART1->DR;
    DMA1_Channel4->CMAR = (uint32_t)s_buf;
    DMA1_Channel4->CCR  = DMA_CCR_MINC | DMA_CCR_DIR;
}

static int ocupado(void)
{
    return (DMA1_Channel4->CCR & DMA_CCR_EN) && !(DMA1->ISR & DMA_ISR_TCIF4);
}

void uart_dma_enviar(const char *txt, uint32_t len)
{
    if (len > BUF_LARGO) {
        len = BUF_LARGO;
    }
    while (ocupado()) {
        vTaskDelay(1);
    }

    DMA1_Channel4->CCR &= ~DMA_CCR_EN;
    DMA1->IFCR = DMA_IFCR_CGIF4;
    for (uint32_t i = 0; i < len; i++) {
        s_buf[i] = txt[i];
    }
    DMA1_Channel4->CNDTR = len;
    USART1->SR &= ~USART_SR_TC;
    DMA1_Channel4->CCR |= DMA_CCR_EN;
}
