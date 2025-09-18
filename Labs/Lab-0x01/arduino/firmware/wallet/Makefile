# AVR Makefile for Wallet
# Target device configuration
MCU = atmega328p
F_CPU = 16000000UL
BAUD = 115200

# Programmer configuration
PROGRAMMER = arduino
PORT = /dev/ttyUSB0

# Project name
TARGET = wallet

# Source files
SOURCES = $(TARGET).c

# Object files
OBJECTS = $(SOURCES:.c=.o)

# Compiler and tools
CC = avr-gcc
OBJCOPY = avr-objcopy
OBJDUMP = avr-objdump
SIZE = avr-size
AVRDUDE = avrdude

# Compiler flags
CFLAGS = -Os -DF_CPU=$(F_CPU) -mmcu=$(MCU) -Wall -Wextra
CFLAGS += -ffunction-sections -fdata-sections
CFLAGS += -std=gnu99
# Add flag for no jump tables if needed (as seen in arduino-cli logs)
# CFLAGS += -fno-jump-tables

# Linker flags
LDFLAGS = -mmcu=$(MCU) -Wl,--gc-sections

# AVRDUDE flags
AVRDUDE_FLAGS = -c $(PROGRAMMER) -p $(MCU) -P $(PORT) -b $(BAUD)

# Targets
.PHONY: all clean upload size disasm

all: $(TARGET).hex

# Compile C source files
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# Link object files
$(TARGET).elf: $(OBJECTS)
	$(CC) $(LDFLAGS) -o $@ $^

# Convert ELF to HEX
$(TARGET).hex: $(TARGET).elf
	$(OBJCOPY) -O ihex -R .eeprom $< $@

# Upload to device
upload: $(TARGET).hex
	$(AVRDUDE) $(AVRDUDE_FLAGS) -U flash:w:$<:i

# Display size information
size: $(TARGET).elf
	$(SIZE) --mcu=$(MCU) --format=avr $<

# Generate disassembly
disasm: $(TARGET).elf
	$(OBJDUMP) -d $< > $(TARGET).disasm

# Clean build files
clean:
	rm -f $(OBJECTS) $(TARGET).elf $(TARGET).hex $(TARGET).disasm

# Set fuses for Arduino Uno
fuses:
	$(AVRDUDE) $(AVRDUDE_FLAGS) \
		-U lfuse:w:0xFF:m \
		-U hfuse:w:0xDE:m \
		-U efuse:w:0xFD:m