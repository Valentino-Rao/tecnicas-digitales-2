#include "usb_cdc.h"
#include "board.h"
#include "FreeRTOS.h"
#include "task.h"

#define EPR(n)          (*(volatile uint32_t *)(USB_BASE + 4u * (n)))
#define PMA(off)        (*(volatile uint32_t *)(USB_PMAADDR + 2u * (off)))

#define EP_CTR_RX       0x8000u
#define EP_DTOG_RX      0x4000u
#define EP_STAT_RX      0x3000u
#define EP_SETUP        0x0800u
#define EP_CTR_TX       0x0080u
#define EP_DTOG_TX      0x0040u
#define EP_STAT_TX      0x0030u
#define EP_FIJOS        0x070Fu

#define EP_BULK         0x0000u
#define EP_CONTROL      0x0200u
#define EP_INTERRUPT    0x0600u

#define STAT_STALL      1u
#define STAT_NAK        2u
#define STAT_VALID      3u

#define EP0_TX          0x40u
#define EP0_RX          0x80u
#define EP1_TX          0xC0u
#define EP2_TX          0x100u
#define EP3_RX          0x110u
#define PAQ             64u

#define TX_LARGO        128u

static const uint8_t desc_dispositivo[18] = {
    18, 1, 0x00, 0x02, 0x02, 0x00, 0x00, PAQ,
    0x83, 0x04, 0x40, 0x57, 0x00, 0x01, 1, 2, 0, 1
};

static const uint8_t desc_config[67] = {
    9, 2, 67, 0, 2, 1, 0, 0x80, 50,
    9, 4, 0, 0, 1, 0x02, 0x02, 0x01, 0,
    5, 0x24, 0x00, 0x10, 0x01,
    5, 0x24, 0x01, 0x00, 0x01,
    4, 0x24, 0x02, 0x02,
    5, 0x24, 0x06, 0x00, 0x01,
    7, 5, 0x82, 0x03, 8, 0, 16,
    9, 4, 1, 0, 2, 0x0A, 0x00, 0x00, 0,
    7, 5, 0x03, 0x02, PAQ, 0, 0,
    7, 5, 0x81, 0x02, PAQ, 0, 0
};

static const uint8_t desc_idioma[4] = { 4, 3, 0x09, 0x04 };
static const char txt_fabricante[] = "UTN FRC";
static const char txt_producto[] = "Ecualizador EA2-TD2";

static uint8_t s_desc_txt[2u + 2u * 32u];
static uint8_t s_linea[7] = { 0x00, 0xC2, 0x01, 0x00, 0, 0, 8 };
static uint8_t s_resp[2];

static const uint8_t *s_ctl_ptr;
static uint16_t s_ctl_resta;
static uint8_t  s_ctl_zlp;
static uint8_t  s_dir_nueva;
static uint8_t  s_espera_linea;

static volatile uint8_t s_configurado;
static volatile uint8_t s_abierto;
static volatile uint8_t s_recien_abierto;

static uint8_t  s_tx[TX_LARGO];
static uint16_t s_tx_pos;
static uint16_t s_tx_resta;
static uint8_t  s_tx_zlp;
static volatile uint8_t s_tx_ocupado;

static void pma_escribir(uint16_t off, const uint8_t *src, uint16_t n)
{
    for (uint16_t i = 0; i < n; i += 2u) {
        uint16_t w = src[i];
        if ((uint16_t)(i + 1u) < n) {
            w |= (uint16_t)src[i + 1u] << 8;
        }
        PMA(off + i) = w;
    }
}

static void pma_leer(uint16_t off, uint8_t *dst, uint16_t n)
{
    for (uint16_t i = 0; i < n; i += 2u) {
        uint16_t w = (uint16_t)PMA(off + i);
        dst[i] = (uint8_t)w;
        if ((uint16_t)(i + 1u) < n) {
            dst[i + 1u] = (uint8_t)(w >> 8);
        }
    }
}

static uint16_t cuenta_rx(uint8_t ep)
{
    return (uint16_t)(PMA(8u * ep + 6u) & 0x3FFu);
}

static void stat_tx(uint8_t ep, uint32_t stat)
{
    uint32_t r = EPR(ep);
    EPR(ep) = (r & EP_FIJOS) | EP_CTR_RX | EP_CTR_TX | ((r & EP_STAT_TX) ^ (stat << 4));
}

static void stat_rx(uint8_t ep, uint32_t stat)
{
    uint32_t r = EPR(ep);
    EPR(ep) = (r & EP_FIJOS) | EP_CTR_RX | EP_CTR_TX | ((r & EP_STAT_RX) ^ (stat << 12));
}

static void limpiar_ctr_rx(uint8_t ep)
{
    EPR(ep) = (EPR(ep) & EP_FIJOS) | EP_CTR_TX;
}

static void limpiar_ctr_tx(uint8_t ep)
{
    EPR(ep) = (EPR(ep) & EP_FIJOS) | EP_CTR_RX;
}

static void ep_iniciar(uint8_t ep, uint32_t tipo, uint32_t rx, uint32_t tx)
{
    uint32_t r = EPR(ep);
    EPR(ep) = tipo | ep
            | (r & (EP_DTOG_RX | EP_DTOG_TX))
            | ((r & EP_STAT_RX) ^ (rx << 12))
            | ((r & EP_STAT_TX) ^ (tx << 4));
}

static void ep_enviar(uint8_t ep, uint16_t off, const uint8_t *dat, uint16_t n)
{
    pma_escribir(off, dat, n);
    PMA(8u * ep + 2u) = n;
    stat_tx(ep, STAT_VALID);
}

static void ctl_siguiente(void)
{
    uint16_t n = s_ctl_resta > PAQ ? PAQ : s_ctl_resta;
    if (n == 0u && !s_ctl_zlp) {
        return;
    }
    ep_enviar(0, EP0_TX, s_ctl_ptr, n);
    s_ctl_ptr += n;
    s_ctl_resta -= n;
    if (n < PAQ) {
        s_ctl_zlp = 0;
    }
}

static void ctl_responder(const uint8_t *dat, uint16_t n, uint16_t pedido)
{
    if (n > pedido) {
        n = pedido;
    }
    s_ctl_ptr = dat;
    s_ctl_resta = n;
    s_ctl_zlp = (n < pedido && (n % PAQ) == 0u) ? 1u : 0u;
    if (n == 0u) {
        ep_enviar(0, EP0_TX, dat, 0);
        return;
    }
    ctl_siguiente();
}

static void ctl_ok(void)
{
    ep_enviar(0, EP0_TX, s_resp, 0);
}

static void ctl_stall(void)
{
    stat_tx(0, STAT_STALL);
}

static uint16_t armar_texto(const char *t)
{
    uint16_t n = 0;
    while (t[n] != '\0' && n < 32u) {
        s_desc_txt[2u + 2u * n] = (uint8_t)t[n];
        s_desc_txt[3u + 2u * n] = 0;
        n++;
    }
    s_desc_txt[0] = (uint8_t)(2u + 2u * n);
    s_desc_txt[1] = 3;
    return s_desc_txt[0];
}

static void pedir_descriptor(uint16_t valor, uint16_t largo)
{
    uint8_t tipo = (uint8_t)(valor >> 8);
    uint8_t ind = (uint8_t)valor;

    if (tipo == 1u) {
        ctl_responder(desc_dispositivo, sizeof desc_dispositivo, largo);
    } else if (tipo == 2u) {
        ctl_responder(desc_config, sizeof desc_config, largo);
    } else if (tipo == 3u && ind == 0u) {
        ctl_responder(desc_idioma, sizeof desc_idioma, largo);
    } else if (tipo == 3u && ind == 1u) {
        ctl_responder(s_desc_txt, armar_texto(txt_fabricante), largo);
    } else if (tipo == 3u && ind == 2u) {
        ctl_responder(s_desc_txt, armar_texto(txt_producto), largo);
    } else {
        ctl_stall();
    }
}

static void atender_setup(void)
{
    uint8_t s[8];
    pma_leer(EP0_RX, s, 8);
    limpiar_ctr_rx(0);

    uint8_t  tipo = s[0];
    uint8_t  pedido = s[1];
    uint16_t valor = (uint16_t)(s[2] | (s[3] << 8));
    uint16_t largo = (uint16_t)(s[6] | (s[7] << 8));

    s_ctl_resta = 0;
    s_ctl_zlp = 0;

    if ((tipo & 0x60u) == 0x00u) {
        switch (pedido) {
        case 0:
            s_resp[0] = 0;
            s_resp[1] = 0;
            ctl_responder(s_resp, 2, largo);
            break;
        case 1:
        case 3:
            ctl_ok();
            break;
        case 5:
            s_dir_nueva = (uint8_t)(valor & 0x7Fu);
            ctl_ok();
            break;
        case 6:
            pedir_descriptor(valor, largo);
            break;
        case 8:
            s_resp[0] = s_configurado;
            ctl_responder(s_resp, 1, largo);
            break;
        case 9:
            s_configurado = (uint8_t)valor;
            s_tx_ocupado = 0;
            ep_iniciar(1, EP_BULK, 0, STAT_NAK);
            ep_iniciar(2, EP_INTERRUPT, 0, STAT_NAK);
            ep_iniciar(3, EP_BULK, STAT_VALID, 0);
            ctl_ok();
            break;
        case 10:
            s_resp[0] = 0;
            ctl_responder(s_resp, 1, largo);
            break;
        case 11:
            ctl_ok();
            break;
        default:
            ctl_stall();
            break;
        }
    } else if ((tipo & 0x60u) == 0x20u) {
        switch (pedido) {
        case 0x20:
            s_espera_linea = 1;
            break;
        case 0x21:
            ctl_responder(s_linea, sizeof s_linea, largo);
            break;
        case 0x22:
            if ((valor & 1u) && !s_abierto) {
                s_recien_abierto = 1;
            }
            s_abierto = (uint8_t)(valor & 1u);
            ctl_ok();
            break;
        default:
            ctl_stall();
            break;
        }
    } else {
        ctl_stall();
    }
    stat_rx(0, STAT_VALID);
}

static void tx_siguiente(void)
{
    uint16_t n = s_tx_resta > PAQ ? PAQ : s_tx_resta;
    if (n == 0u && !s_tx_zlp) {
        s_tx_ocupado = 0;
        return;
    }
    ep_enviar(1, EP1_TX, &s_tx[s_tx_pos], n);
    s_tx_pos += n;
    s_tx_resta -= n;
    if (n < PAQ) {
        s_tx_zlp = 0;
    } else if (s_tx_resta == 0u) {
        s_tx_zlp = 1;
    }
}

static void reiniciar(void)
{
    PMA(0x00) = EP0_TX;  PMA(0x02) = 0;  PMA(0x04) = EP0_RX;  PMA(0x06) = 0x8400u;
    PMA(0x08) = EP1_TX;  PMA(0x0A) = 0;  PMA(0x0C) = 0;       PMA(0x0E) = 0;
    PMA(0x10) = EP2_TX;  PMA(0x12) = 0;  PMA(0x14) = 0;       PMA(0x16) = 0;
    PMA(0x18) = 0;       PMA(0x1A) = 0;  PMA(0x1C) = EP3_RX;  PMA(0x1E) = 0x8400u;

    ep_iniciar(0, EP_CONTROL, STAT_VALID, STAT_NAK);
    ep_iniciar(1, EP_BULK, 0, STAT_NAK);
    ep_iniciar(2, EP_INTERRUPT, 0, STAT_NAK);
    ep_iniciar(3, EP_BULK, STAT_VALID, 0);

    USB->DADDR = USB_DADDR_EF;
    s_configurado = 0;
    s_abierto = 0;
    s_tx_ocupado = 0;
    s_dir_nueva = 0;
    s_espera_linea = 0;
}

void USB_LP_CAN1_RX0_IRQHandler(void)
{
    uint32_t istr = USB->ISTR;

    if (istr & USB_ISTR_RESET) {
        USB->ISTR = (uint16_t)~USB_ISTR_RESET;
        reiniciar();
        return;
    }

    while ((istr = USB->ISTR) & USB_ISTR_CTR) {
        uint8_t ep = (uint8_t)(istr & USB_ISTR_EP_ID);
        uint32_t r = EPR(ep);

        if (ep == 0u) {
            if (r & EP_CTR_TX) {
                limpiar_ctr_tx(0);
                if (s_dir_nueva) {
                    USB->DADDR = USB_DADDR_EF | s_dir_nueva;
                    s_dir_nueva = 0;
                }
                if (s_ctl_resta || s_ctl_zlp) {
                    ctl_siguiente();
                }
            }
            if (r & EP_CTR_RX) {
                if (r & EP_SETUP) {
                    atender_setup();
                } else {
                    uint16_t n = cuenta_rx(0);
                    if (s_espera_linea && n >= sizeof s_linea) {
                        pma_leer(EP0_RX, s_linea, sizeof s_linea);
                        s_espera_linea = 0;
                        limpiar_ctr_rx(0);
                        ctl_ok();
                    } else {
                        limpiar_ctr_rx(0);
                    }
                    stat_rx(0, STAT_VALID);
                }
            }
        } else if (ep == 1u) {
            limpiar_ctr_tx(1);
            tx_siguiente();
        } else if (ep == 2u) {
            limpiar_ctr_tx(2);
        } else if (ep == 3u) {
            limpiar_ctr_rx(3);
            stat_rx(3, STAT_VALID);
        } else {
            EPR(ep) = EPR(ep) & EP_FIJOS;
        }
    }

    if (istr & (USB_ISTR_SUSP | USB_ISTR_WKUP | USB_ISTR_ERR | USB_ISTR_PMAOVR | USB_ISTR_SOF | USB_ISTR_ESOF)) {
        USB->ISTR = (uint16_t)~(USB_ISTR_SUSP | USB_ISTR_WKUP | USB_ISTR_ERR |
                                USB_ISTR_PMAOVR | USB_ISTR_SOF | USB_ISTR_ESOF);
    }
}

void usb_cdc_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPAEN;
    GPIOA->CRH = (GPIOA->CRH & ~(0xFu << 16)) | (0x2u << 16);
    GPIOA->BRR = 1u << 12;
    vTaskDelay(pdMS_TO_TICKS(20));
    GPIOA->CRH = (GPIOA->CRH & ~(0xFu << 16)) | (0x4u << 16);

    RCC->APB1ENR |= RCC_APB1ENR_USBEN;
    USB->CNTR = USB_CNTR_FRES;
    vTaskDelay(1);
    USB->CNTR = 0;
    USB->ISTR = 0;
    USB->BTABLE = 0;
    USB->CNTR = USB_CNTR_CTRM | USB_CNTR_RESETM;

    NVIC_SetPriority(USB_LP_CAN1_RX0_IRQn, 8);
    NVIC_EnableIRQ(USB_LP_CAN1_RX0_IRQn);
}

void usb_cdc_enviar(const char *txt, uint32_t len)
{
    if (!s_configurado || s_tx_ocupado) {
        return;
    }
    if (len > TX_LARGO) {
        len = TX_LARGO;
    }
    taskENTER_CRITICAL();
    for (uint32_t i = 0; i < len; i++) {
        s_tx[i] = (uint8_t)txt[i];
    }
    s_tx_pos = 0;
    s_tx_resta = (uint16_t)len;
    s_tx_zlp = 0;
    s_tx_ocupado = 1;
    tx_siguiente();
    taskEXIT_CRITICAL();
}

int usb_cdc_recien_abierto(void)
{
    if (s_recien_abierto) {
        s_recien_abierto = 0;
        return 1;
    }
    return 0;
}
