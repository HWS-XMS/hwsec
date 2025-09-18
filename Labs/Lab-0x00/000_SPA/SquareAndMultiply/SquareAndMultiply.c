#include <avr/io.h>
#include <util/delay.h>
#include <stdint.h>

#define BAUD 115200
#include <util/setbaud.h>

#define DELAY_CYCLES(n)       __builtin_avr_delay_cycles(n)
#define PRIVATE_KEY_LENGTH    32
#define TRIGGER_PIN           14  // A0 on Arduino Uno corresponds to PC0 (pin 14)

#define KEY_BIT_0   0
#define KEY_BIT_1   0
#define KEY_BIT_2   0
#define KEY_BIT_3   0
#define KEY_BIT_4   0
#define KEY_BIT_5   0
#define KEY_BIT_6   0
#define KEY_BIT_7   0
#define KEY_BIT_8   0
#define KEY_BIT_9   0
#define KEY_BIT_10  0
#define KEY_BIT_11  0
#define KEY_BIT_12  0
#define KEY_BIT_13  0
#define KEY_BIT_14  0
#define KEY_BIT_15  0
#define KEY_BIT_16  0
#define KEY_BIT_17  0
#define KEY_BIT_18  0
#define KEY_BIT_19  0
#define KEY_BIT_20  0
#define KEY_BIT_21  0
#define KEY_BIT_22  0
#define KEY_BIT_23  0
#define KEY_BIT_24  0
#define KEY_BIT_25  0
#define KEY_BIT_26  0
#define KEY_BIT_27  0
#define KEY_BIT_28  0
#define KEY_BIT_29  0
#define KEY_BIT_30  0
#define KEY_BIT_31  0

uint8_t private_key[PRIVATE_KEY_LENGTH];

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

__attribute__((optimize("O0")))
uint64_t inline SQUARE_SIMULATION(){
  uint64_t res = 2;
  res *= 2;
  res *= 2;
  res *= 2;
  return res;
}

__attribute__((optimize("O0")))
uint64_t inline MULTIPLY_SIMULATION(){
    uint64_t res = 3;
    res *= 3;
    res *= 3;
    res *= 3;
    res *= 3;
    res *= 3;
    return res;
}

typedef enum {
  CMD_PERFORM_MODULAR_EXPONENTIATION  = 0x30,
  CMD_GET_KEY_SIZE         			      = 0x31
} cmd_t;

int main(void) {
    // Initialize trigger pin (A0 = PC0)
    DDRC |= _BV(DDC0);  // Set PC0 as output
    PORTC &= ~_BV(PORTC0); // Set low
    
    // Initialize UART
    uart_init();
    
    // Wait for serial connection
    _delay_ms(200);
    
    // Initialize private key
    private_key[0]  = KEY_BIT_0;
    private_key[1]  = KEY_BIT_1;
    private_key[2]  = KEY_BIT_2;
    private_key[3]  = KEY_BIT_3;
    private_key[4]  = KEY_BIT_4;
    private_key[5]  = KEY_BIT_5;
    private_key[6]  = KEY_BIT_6;
    private_key[7]  = KEY_BIT_7;
    private_key[8]  = KEY_BIT_8;
    private_key[9]  = KEY_BIT_9;
    private_key[10] = KEY_BIT_10;
    private_key[11] = KEY_BIT_11;
    private_key[12] = KEY_BIT_12;
    private_key[13] = KEY_BIT_13;
    private_key[14] = KEY_BIT_14;
    private_key[15] = KEY_BIT_15;
    private_key[16] = KEY_BIT_16;
    private_key[17] = KEY_BIT_17;
    private_key[18] = KEY_BIT_18;
    private_key[19] = KEY_BIT_19;
    private_key[20] = KEY_BIT_20;
    private_key[21] = KEY_BIT_21;
    private_key[22] = KEY_BIT_22;
    private_key[23] = KEY_BIT_23;
    private_key[24] = KEY_BIT_24;
    private_key[25] = KEY_BIT_25;
    private_key[26] = KEY_BIT_26;
    private_key[27] = KEY_BIT_27;
    private_key[28] = KEY_BIT_28;
    private_key[29] = KEY_BIT_29;
    private_key[30] = KEY_BIT_30;
    private_key[31] = KEY_BIT_31;
    
    // Main loop
    while (1) {
        if (uart_available()) {
            cmd_t CMD = (cmd_t)uart_getchar();
            switch (CMD) {
                case CMD_PERFORM_MODULAR_EXPONENTIATION: {
                    PORTC |= _BV(PORTC0);  // Trigger high
                    DELAY_CYCLES(2000);
                    for (int i = 0; i < PRIVATE_KEY_LENGTH; i++) {
                        SQUARE_SIMULATION();
                        if (private_key[i]) {
                            MULTIPLY_SIMULATION();
                        }
                        DELAY_CYCLES(1000);
                    }
                    DELAY_CYCLES(2000);
                    PORTC &= ~_BV(PORTC0); // Trigger low
                    break;
                }
                case CMD_GET_KEY_SIZE: {
                    uart_putchar((uint8_t)((PRIVATE_KEY_LENGTH >> 0) & 0x000000FF));
                    uart_putchar((uint8_t)((PRIVATE_KEY_LENGTH >> 8) & 0x000000FF));
                    break;
                }
            }
        }
    }
    
    return 0;
}