#ifndef ADC_DMA_H
#define ADC_DMA_H

#include <stdint.h>
#include "FreeRTOS.h"
#include "task.h"

#define ADC_N_CANALES      3u
#define ADC_SOBREMUESTREO  16u

void adc_dma_init(void);

void adc_dma_iniciar(TaskHandle_t tarea);

void adc_dma_promedios(uint16_t prom[ADC_N_CANALES]);

#endif
