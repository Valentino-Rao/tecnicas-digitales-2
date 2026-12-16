#ifndef USB_CDC_H
#define USB_CDC_H

#include <stdint.h>

void usb_cdc_init(void);
void usb_cdc_enviar(const char *txt, uint32_t len);
int usb_cdc_recien_abierto(void);

#endif
