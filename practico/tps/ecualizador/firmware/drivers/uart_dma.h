#ifndef UART_DMA_H
#define UART_DMA_H

#include <stdint.h>

/* USART1 a 115200 8N1 en PA9 (TX) / PA10 (RX), transmision por DMA1 canal 4 */
void uart_dma_init(void);

/* Copia el texto a un buffer propio y lo manda por DMA. Si todavia se esta
 * mandando la linea anterior, espera cediendo la CPU a otras tareas.
 * Maximo 127 caracteres. */
void uart_dma_enviar(const char *txt, uint32_t len);

#endif
