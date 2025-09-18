#include <avr/io.h>
#include <avr/eeprom.h>
#include <util/delay.h>
#include <stdint.h>

#define BAUD 115200
#include <util/setbaud.h>

#define UID_SIZE 16

// UART functions
void uart_init(void) {
    UBRR0H = UBRRH_VALUE;
    UBRR0L = UBRRL_VALUE;
    
#if USE_2X
    UCSR0A |= _BV(U2X0);
#else
    UCSR0A &= ~(_BV(U2X0));
#endif
    
    UCSR0C = _BV(UCSZ01) | _BV(UCSZ00); // 8-bit data
    UCSR0B = _BV(RXEN0) | _BV(TXEN0);   // Enable RX and TX
}

void uart_putchar(char c) {
    loop_until_bit_is_set(UCSR0A, UDRE0);
    UDR0 = c;
}

uint8_t uart_getchar(void) {
    loop_until_bit_is_set(UCSR0A, RXC0);
    return UDR0;
}

uint8_t uart_available(void) {
    return (UCSR0A & _BV(RXC0)) != 0;
}

typedef enum {
  CMD_READ_EEPROM  = 0x30,
  CMD_WRITE_EEPROM = 0x31
} cmd_t;

int main(void) {
    // Initialize UART
    uart_init();
    
    // Wait for serial connection
    _delay_ms(200);
    
    // Main loop
    while (1) {
        if (uart_available()) {
            cmd_t CMD = (cmd_t)uart_getchar();
            switch (CMD) {
                
                case CMD_READ_EEPROM: {
                    uint32_t number_of_transmitted_bits = 0;
                    while (number_of_transmitted_bits < UID_SIZE) {
                        uint8_t value = eeprom_read_byte((uint8_t*)number_of_transmitted_bits);
                        uart_putchar(value);
                        number_of_transmitted_bits++;
                    }
                    break;
                }
                
                case CMD_WRITE_EEPROM: {
                    uint32_t number_of_received_bits = 0;
                    while (number_of_received_bits < UID_SIZE) {
                        if (uart_available()) {
                            uint8_t value = uart_getchar();
                            eeprom_write_byte((uint8_t*)number_of_received_bits, value);
                            number_of_received_bits++;
                        }
                    }
                    break;
                }
            }
        }
    }
    
    return 0;
}