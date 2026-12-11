/*
 * adc_dma.c - ADC1 en barrido de 3 canales con transferencia por DMA
 *
 * Cada 20 ms la tarea de adquisicion pide una rafaga: el ADC convierte
 * PA0, PA1, PA2, PA0, PA1, ... (modo continuo + barrido) y el DMA1 canal 1
 * copia cada resultado al buffer sin intervencion de la CPU. Cuando se
 * llenan 16 barridos (48 muestras) la ISR del DMA detiene el ADC y avisa.
 *
 * Tiempo de muestreo 239,5 ciclos a 12 MHz: 21 us por conversion,
 * ~1 ms por rafaga. Las envolventes vienen de detectores de pico con
 * capacitor, asi que el tiempo largo de muestreo no les cuesta nada.
 */
#include "adc_dma.h"
#include "board.h"

#define N_MUESTRAS  (ADC_N_CANALES * ADC_SOBREMUESTREO)

static volatile uint16_t s_buf[N_MUESTRAS];
static TaskHandle_t      s_tarea;

void adc_dma_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPAEN | RCC_APB2ENR_ADC1EN;
    RCC->AHBENR  |= RCC_AHBENR_DMA1EN;

    /* PA0..PA2 entradas analogicas (MODE = 00, CNF = 00) */
    GPIOA->CRL &= ~0x00000FFFu;

    /* Reloj del ADC: 72 MHz / 6 = 12 MHz (maximo 14 MHz) */
    RCC->CFGR = (RCC->CFGR & ~RCC_CFGR_ADCPRE) | RCC_CFGR_ADCPRE_DIV6;

    /* 239,5 ciclos de muestreo en los canales 0, 1 y 2 */
    ADC1->SMPR2 = (7u << ADC_SMPR2_SMP0_Pos) |
                  (7u << ADC_SMPR2_SMP1_Pos) |
                  (7u << ADC_SMPR2_SMP2_Pos);

    /* Secuencia regular de 3 conversiones: canal 0, 1, 2 */
    ADC1->SQR1 = (ADC_N_CANALES - 1u) << ADC_SQR1_L_Pos;
    ADC1->SQR3 = (ADC_CH_GRAVES << 0) | (ADC_CH_MEDIOS << 5) | (ADC_CH_AGUDOS << 10);

    ADC1->CR1 = ADC_CR1_SCAN;
    /* Disparo por software (EXTSEL = 111 SWSTART), DMA habilitado */
    ADC1->CR2 = ADC_CR2_EXTTRIG | (7u << ADC_CR2_EXTSEL_Pos) | ADC_CR2_DMA;

    /* Encender, esperar estabilizacion (>1 us) y calibrar */
    ADC1->CR2 |= ADC_CR2_ADON;
    for (volatile int i = 0; i < 1000; i++) { }
    ADC1->CR2 |= ADC_CR2_RSTCAL;
    while (ADC1->CR2 & ADC_CR2_RSTCAL) { }
    ADC1->CR2 |= ADC_CR2_CAL;
    while (ADC1->CR2 & ADC_CR2_CAL) { }

    /* DMA1 canal 1: periferico (ADC1->DR) -> memoria, 16 bits, incrementa
     * memoria, interrupcion al completar */
    DMA1_Channel1->CPAR = (uint32_t)&ADC1->DR;
    DMA1_Channel1->CMAR = (uint32_t)s_buf;
    DMA1_Channel1->CCR  = DMA_CCR_MINC | DMA_CCR_PSIZE_0 | DMA_CCR_MSIZE_0 |
                          DMA_CCR_PL_1 | DMA_CCR_TCIE;

    NVIC_SetPriority(DMA1_Channel1_IRQn, 6);
    NVIC_EnableIRQ(DMA1_Channel1_IRQn);
}

void adc_dma_iniciar(TaskHandle_t tarea)
{
    s_tarea = tarea;

    /* Descartar cualquier pedido de DMA viejo para que la rafaga arranque
     * alineada en el canal 0 */
    ADC1->CR2 &= ~ADC_CR2_DMA;
    (void)ADC1->DR;
    ADC1->CR2 |= ADC_CR2_DMA;

    DMA1_Channel1->CCR  &= ~DMA_CCR_EN;
    DMA1->IFCR           = DMA_IFCR_CGIF1;
    DMA1_Channel1->CNDTR = N_MUESTRAS;
    DMA1_Channel1->CCR  |= DMA_CCR_EN;

    ADC1->CR2 |= ADC_CR2_CONT;
    ADC1->CR2 |= ADC_CR2_SWSTART;
}

void DMA1_Channel1_IRQHandler(void)
{
    if (DMA1->ISR & DMA_ISR_TCIF1) {
        /* Cortar el modo continuo: el ADC termina el barrido en curso y para */
        ADC1->CR2 &= ~ADC_CR2_CONT;
        DMA1_Channel1->CCR &= ~DMA_CCR_EN;
        DMA1->IFCR = DMA_IFCR_CGIF1;

        BaseType_t despertar = pdFALSE;
        if (s_tarea != NULL) {
            vTaskNotifyGiveFromISR(s_tarea, &despertar);
        }
        portYIELD_FROM_ISR(despertar);
    } else {
        DMA1->IFCR = DMA_IFCR_CGIF1;
    }
}

void adc_dma_promedios(uint16_t prom[ADC_N_CANALES])
{
    uint32_t suma[ADC_N_CANALES] = {0};
    for (uint32_t i = 0; i < N_MUESTRAS; i++) {
        suma[i % ADC_N_CANALES] += s_buf[i];
    }
    for (uint32_t c = 0; c < ADC_N_CANALES; c++) {
        prom[c] = (uint16_t)((suma[c] + ADC_SOBREMUESTREO / 2) / ADC_SOBREMUESTREO);
    }
}
