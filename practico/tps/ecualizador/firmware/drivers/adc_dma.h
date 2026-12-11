#ifndef ADC_DMA_H
#define ADC_DMA_H

#include <stdint.h>
#include "FreeRTOS.h"
#include "task.h"

#define ADC_N_CANALES      3u
#define ADC_SOBREMUESTREO  16u   /* 16 barridos de los 3 canales por ciclo */

/* Configura ADC1 en modo barrido (PA0, PA1, PA2) con DMA1 canal 1 */
void adc_dma_init(void);

/* Dispara una rafaga de ADC_SOBREMUESTREO barridos. Al terminar, la ISR
 * del DMA despierta a 'tarea' con una notificacion. */
void adc_dma_iniciar(TaskHandle_t tarea);

/* Promedio de la ultima rafaga, en cuentas (0..4095) */
void adc_dma_promedios(uint16_t prom[ADC_N_CANALES]);

#endif
