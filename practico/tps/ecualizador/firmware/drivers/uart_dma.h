#ifndef UART_DMA_H
#define UART_DMA_H

#include <stdint.h>

void uart_dma_init(void);

void uart_dma_enviar(const char *txt, uint32_t len);

#endif
