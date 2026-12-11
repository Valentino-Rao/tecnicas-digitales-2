/*
 * board.h - Pines de la Blue Pill en la placa del ecualizador
 *
 * Sale del ruteo de la placa (ecualizador.kicad_pcb, conectores J5/J6/J7/J8):
 *
 *   PA0  ADC_B   envolvente de graves   (J6 pin 5)
 *   PA1  ADC_M   envolvente de medios   (J6 pin 6)
 *   PA2  ADC_T   envolvente de agudos   (J6 pin 7)
 *   PB12 EXTI    comparador de recorte, activo en ALTO: sin recorte Q1
 *                (BC547) conduce y lo tiene en 0 V; al recortar Q1 se
 *                corta y R39 10k lo sube a 3V3            (J5 pin 20)
 *   PB5  BTN     pulsador MODO SW1, activo en BAJO (pull-up R41 10k,
 *                antirrebote C27 100 nF)                  (J5 pin 8)
 *   PB6  I2C1_SCL  OLED                                    (J5 pin 7)
 *   PB7  I2C1_SDA  OLED                                    (J5 pin 6)
 *   PA9  USART1_TX telemetria hacia la PC (J8 pin 2)       (J5 pin 15)
 *   PA10 USART1_RX                         (J8 pin 3)      (J5 pin 14)
 *
 * Pines libres que usa el firmware:
 *   PC13 LED de la Blue Pill (activo en bajo): parpadea 1 vez por segundo.
 *   PB13 salida de depuracion: sube dentro de la ISR de recorte. Sirve para
 *        medir con el osciloscopio el retardo comparador -> ISR (< 20 us).
 *
 * Nota: el anteproyecto proponia PB0/PB1 para recorte y pulsador; la placa
 * quedo ruteada con PB12 y PB5, que es lo que vale.
 */
#ifndef BOARD_H
#define BOARD_H

#include "stm32f103xb.h"

/* Canales del ADC1 (PA0..PA2 = ADC1_IN0..IN2) */
#define ADC_CH_GRAVES   0u
#define ADC_CH_MEDIOS   1u
#define ADC_CH_AGUDOS   2u

#define CLIP_PIN        12u     /* PB12 */
#define BTN_PIN         5u      /* PB5  */
#define DBG_PIN         13u     /* PB13 */
#define LED_PIN         13u     /* PC13 */

#define OLED_I2C_ADDR   0x3Cu   /* 7 bits (0x78 en 8 bits) */

#endif
