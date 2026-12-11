# Firmware del ecualizador - Blue Pill (STM32F103C8) con FreeRTOS
#
#   make                 compila (SSD1306)
#   make OLED=SH1106     compila para un OLED con controlador SH1106
#   make flash           graba con ST-Link (OpenOCD)
#   make flash-uart PORT=/dev/ttyUSB0   graba por el bootloader serie (BOOT0 = 1)

PREFIX  = arm-none-eabi-
CC      = $(PREFIX)gcc
OBJCOPY = $(PREFIX)objcopy
SIZE    = $(PREFIX)size

BUILD   = build
TARGET  = $(BUILD)/ecualizador

CFLAGS  = -mcpu=cortex-m3 -mthumb -Os -g -Wall -Wextra -std=c11
CFLAGS += -ffunction-sections -fdata-sections -MMD -MP
CFLAGS += -DSTM32F103xB
CFLAGS += -Icore -Idrivers -Icmsis -Icmsis/m-profile
CFLAGS += -Ifreertos/kernel/include -Ifreertos/kernel/portable/GCC/ARM_CM3

ifeq ($(OLED),SH1106)
CFLAGS += -DOLED_SH1106
endif

LDFLAGS = -T ld/STM32F103XB_FLASH.ld -nostartfiles --specs=nano.specs
LDFLAGS += -Wl,--gc-sections -Wl,--no-warn-rwx-segments -Wl,-Map=$(TARGET).map

SRCS = cmsis/startup_stm32f103xb.s \
       cmsis/system_stm32f1xx.c \
       core/main.c \
       core/task_audio_adc.c \
       core/task_ui.c \
       drivers/adc_dma.c \
       drivers/uart_dma.c \
       drivers/oled.c \
       drivers/entradas.c \
       freertos/kernel/list.c \
       freertos/kernel/queue.c \
       freertos/kernel/tasks.c \
       freertos/kernel/timers.c \
       freertos/kernel/portable/MemMang/heap_4.c \
       freertos/kernel/portable/GCC/ARM_CM3/port.c

OBJS = $(addprefix $(BUILD)/,$(patsubst %.s,%.o,$(SRCS:.c=.o)))
DEPS = $(OBJS:.o=.d)

all: $(TARGET).elf $(TARGET).bin $(TARGET).hex
	$(SIZE) $(TARGET).elf

$(TARGET).elf: $(OBJS)
	$(CC) $(CFLAGS) $^ -o $@ $(LDFLAGS)

%.bin: %.elf
	$(OBJCOPY) -O binary $< $@

%.hex: %.elf
	$(OBJCOPY) -O ihex $< $@

$(BUILD)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/%.o: %.s
	@mkdir -p $(dir $@)
	$(CC) -mcpu=cortex-m3 -mthumb -c $< -o $@

-include $(DEPS)

PORT ?= /dev/ttyUSB0

flash: $(TARGET).elf
	openocd -f interface/stlink.cfg -c "set CPUTAPID 0x2ba01477" \
	        -f target/stm32f1x.cfg -c "program $(TARGET).elf verify reset exit"

flash-uart: $(TARGET).bin
	stm32loader -p $(PORT) -e -w -v $(TARGET).bin

clean:
	rm -rf $(BUILD)

.PHONY: all flash flash-uart clean
