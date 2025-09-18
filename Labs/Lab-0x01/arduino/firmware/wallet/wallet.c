#include <avr/io.h>
#include <avr/interrupt.h>
#include <avr/pgmspace.h>
#include <util/delay.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>

#define BAUD 115200
#include <util/setbaud.h>

#define TRIGGER             3   // PD3
#define PASSWORD_LENGTH     32
#define INVALID_COUNTER_MAX 5

#define	PASSWORD_BYTE_00	104
#define	PASSWORD_BYTE_01	87
#define	PASSWORD_BYTE_02	87
#define	PASSWORD_BYTE_03	102
#define	PASSWORD_BYTE_04	121
#define	PASSWORD_BYTE_05	49
#define	PASSWORD_BYTE_06	52
#define	PASSWORD_BYTE_07	50
#define	PASSWORD_BYTE_08	68
#define	PASSWORD_BYTE_09	49
#define	PASSWORD_BYTE_10	105
#define	PASSWORD_BYTE_11	99
#define	PASSWORD_BYTE_12	74
#define	PASSWORD_BYTE_13	116
#define	PASSWORD_BYTE_14	102
#define	PASSWORD_BYTE_15	79
#define	PASSWORD_BYTE_16	90
#define	PASSWORD_BYTE_17	89
#define	PASSWORD_BYTE_18	112
#define	PASSWORD_BYTE_19	55
#define	PASSWORD_BYTE_20	109
#define	PASSWORD_BYTE_21	83
#define	PASSWORD_BYTE_22	54
#define	PASSWORD_BYTE_23	71
#define	PASSWORD_BYTE_24	99
#define	PASSWORD_BYTE_25	84
#define	PASSWORD_BYTE_26	83
#define	PASSWORD_BYTE_27	67
#define	PASSWORD_BYTE_28	78
#define	PASSWORD_BYTE_29	54
#define	PASSWORD_BYTE_30	55
#define	PASSWORD_BYTE_31	107

#define	RANDOM_WAIT_CYCLES	514

#define SEED_LENGTH         24
#define	SEED_0	"decline"
#define	SEED_1	"service"
#define	SEED_2	"cigar"
#define	SEED_3	"erupt"
#define	SEED_4	"common"
#define	SEED_5	"rate"
#define	SEED_6	"burden"
#define	SEED_7	"spirit"
#define	SEED_8	"school"
#define	SEED_9	"rigid"
#define	SEED_10	"shed"
#define	SEED_11	"crater"
#define	SEED_12	"brush"
#define	SEED_13	"enough"
#define	SEED_14	"flock"
#define	SEED_15	"love"
#define	SEED_16	"grab"
#define	SEED_17	"aspect"
#define	SEED_18	"fit"
#define	SEED_19	"ripple"
#define	SEED_20	"vessel"
#define	SEED_21	"first"
#define	SEED_22	"suffer"
#define	SEED_23	"sense"

uint8_t     random_generated_password[PASSWORD_LENGTH];
const char *seeds[SEED_LENGTH];
uint32_t invalid_counter;

typedef enum {
  CMD_HELP                = 'H',
  CMD_WHOAMI              = 'W',
  CMD_AUTHORIZE           = 'A',
  CMD_READ_SECURE_MEMORY  = 'R',
  CMD_TRIGGER             = 'T',
  CMD_COMPUTE_SUM         = 'S',
  CMD_PING                = 'P',
  CMD_RESET_COUNTER       = 'X'
} cmd_t;

typedef enum {
  USER_NO_PRIVILEDGES     = 0x01,
  USER_SYSTEM_PRIVILEDGES = 0x00
} user_t;

user_t current_user;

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

void uart_puts(const char *s) {
    while (*s) {
        uart_putchar(*s++);
    }
}

void uart_puts_P(const char *s) {
    char c;
    while ((c = pgm_read_byte(s++))) {
        uart_putchar(c);
    }
}

uint8_t uart_getchar(void) {
    loop_until_bit_is_set(UCSR0A, RXC0);
    return UDR0;
}

uint8_t uart_available(void) {
    return (UCSR0A & _BV(RXC0)) != 0;
}

// Function prototypes
void lock_down(void);
int check_priviledged(user_t user);

void initialize_password(void){
  random_generated_password[0]  = PASSWORD_BYTE_00;
  random_generated_password[1]  = PASSWORD_BYTE_01;
  random_generated_password[2]  = PASSWORD_BYTE_02;
  random_generated_password[3]  = PASSWORD_BYTE_03;
  random_generated_password[4]  = PASSWORD_BYTE_04;
  random_generated_password[5]  = PASSWORD_BYTE_05;
  random_generated_password[6]  = PASSWORD_BYTE_06;
  random_generated_password[7]  = PASSWORD_BYTE_07;
  random_generated_password[8]  = PASSWORD_BYTE_08;
  random_generated_password[9]  = PASSWORD_BYTE_09;
  random_generated_password[10] = PASSWORD_BYTE_10;
  random_generated_password[11] = PASSWORD_BYTE_11;
  random_generated_password[12] = PASSWORD_BYTE_12;
  random_generated_password[13] = PASSWORD_BYTE_13;
  random_generated_password[14] = PASSWORD_BYTE_14;
  random_generated_password[15] = PASSWORD_BYTE_15;
  random_generated_password[16] = PASSWORD_BYTE_16;
  random_generated_password[17] = PASSWORD_BYTE_17;
  random_generated_password[18] = PASSWORD_BYTE_18;
  random_generated_password[19] = PASSWORD_BYTE_19;
  random_generated_password[20] = PASSWORD_BYTE_20;
  random_generated_password[21] = PASSWORD_BYTE_21;
  random_generated_password[22] = PASSWORD_BYTE_22;
  random_generated_password[23] = PASSWORD_BYTE_23;
  random_generated_password[24] = PASSWORD_BYTE_24;
  random_generated_password[25] = PASSWORD_BYTE_25;
  random_generated_password[26] = PASSWORD_BYTE_26;
  random_generated_password[27] = PASSWORD_BYTE_27;
  random_generated_password[28] = PASSWORD_BYTE_28;
  random_generated_password[29] = PASSWORD_BYTE_29;
  random_generated_password[30] = PASSWORD_BYTE_30;
  random_generated_password[31] = PASSWORD_BYTE_31;
}

void load_seed(void){
  seeds[0]  = SEED_0;
  seeds[1]  = SEED_1;
  seeds[2]  = SEED_2;
  seeds[3]  = SEED_3;
  seeds[4]  = SEED_4;
  seeds[5]  = SEED_5;
  seeds[6]  = SEED_6;
  seeds[7]  = SEED_7;
  seeds[8]  = SEED_8;
  seeds[9]  = SEED_9;
  seeds[10] = SEED_10;
  seeds[11] = SEED_11;
  seeds[12] = SEED_12;
  seeds[13] = SEED_13;
  seeds[14] = SEED_14;
  seeds[15] = SEED_15;
  seeds[16] = SEED_16;
  seeds[17] = SEED_17;
  seeds[18] = SEED_18;
  seeds[19] = SEED_19;
  seeds[20] = SEED_20;
  seeds[21] = SEED_21;
  seeds[22] = SEED_22;
  seeds[23] = SEED_23;
}

void welcome(void){
  uart_puts("██   ██  █████   ██████ ██   ██     ████████ ██   ██ ███████     ██     ██  █████  ██      ██      ███████ ████████ \r\n");
  uart_puts("██   ██ ██   ██ ██      ██  ██         ██    ██   ██ ██          ██     ██ ██   ██ ██      ██      ██         ██    \r\n");
  uart_puts("███████ ███████ ██      █████          ██    ███████ █████       ██  █  ██ ███████ ██      ██      █████      ██    \r\n");
  uart_puts("██   ██ ██   ██ ██      ██  ██         ██    ██   ██ ██          ██ ███ ██ ██   ██ ██      ██      ██         ██    \r\n");
  uart_puts("██   ██ ██   ██  ██████ ██   ██        ██    ██   ██ ███████      ███ ███  ██   ██ ███████ ███████ ███████    ██    \r\n");
}

void trigger(void) {
  PORTD |= _BV(PORTD3);   // High
  PORTD &= ~_BV(PORTD3);  // Low
}

void help(void){
  uart_puts("Help for Secure-Memory Interface:\r\n");
  uart_puts("Possible Commands are:\r\n");
  uart_puts("\tH:\tPrint this help\r\n");
  uart_puts("\tW:\tReturns the user currently signed in\r\n");
  uart_puts("\tA:\tAuthorization Request. Must be followed by a 32 byte password\r\n");
  uart_puts("\tR:\tRead the secure memory or locks down, if the current user is not authorized.\r\n");
}

void whoami(void){
  if (current_user == USER_NO_PRIVILEDGES){
    uart_puts("UNAUTHORIZED\r\n");
  } else if (current_user == USER_SYSTEM_PRIVILEDGES){
    uart_puts("AUTHORIZED\r\n");
  } else {
    uart_puts("INVALID\r\n");
  }
}

__attribute__((optimize("O0")))
void authorize(void){
  uint8_t temporary_buffer[PASSWORD_LENGTH];
  uint32_t counter = 0;
  while (counter < PASSWORD_LENGTH) {
    if (uart_available()) {
      temporary_buffer[counter] = uart_getchar();
      counter                   = counter + 1;
    }
  }
  trigger();
  // REMOVE FOR THIS SEMESTER ONLY DUE TO INCONSISTENCE
  //__builtin_avr_delay_cycles(RANDOM_WAIT_CYCLES);
  uint8_t password_correct = 1;
  for (uint32_t i = 0; i < PASSWORD_LENGTH; i++) {
    if (temporary_buffer[i] != random_generated_password[i]) {
      password_correct = 0;
    }
  }
  if (password_correct) {
    current_user = USER_SYSTEM_PRIVILEDGES;
  } else {
    current_user = USER_NO_PRIVILEDGES;
    invalid_counter = invalid_counter + 1;
  }
  // Don't let them glitch this one.
  if (invalid_counter >= INVALID_COUNTER_MAX) {lock_down();}
  if (invalid_counter >= INVALID_COUNTER_MAX) {lock_down();}
  if (invalid_counter >= INVALID_COUNTER_MAX) {lock_down();}
}

__attribute__((optimize("O0")))
void lock_down(void) {
  uart_puts("LOCK\r\n");
  while (1) {}
  while (1) {}
  while (1) {}
}

__attribute__((optimize("O0")))
void read_secure_memory(void){
  trigger();
  // Don't let them glitch this one.
  if (!check_priviledged(current_user)) {lock_down();}
  if (!check_priviledged(current_user)) {lock_down();}
  if (!check_priviledged(current_user)) {lock_down();}
  uart_puts("Seeds requested being:\r\n");
  for (int i=0; i<SEED_LENGTH; i++) {
    uart_puts(seeds[i]);
    uart_puts("\r\n");
  }
}

__attribute__((optimize("O0")))
void compute_sum(void){
  trigger();
  __builtin_avr_delay_cycles(1000);
  uint32_t volatile sum = 0;
  for (volatile int i=0; i<1000; i++) {
      sum = sum + i;
  }
  __builtin_avr_delay_cycles(1000);
  uart_putchar((uint8_t)((sum >> 0x18) & 0xFF));
  uart_putchar((uint8_t)((sum >> 0x10) & 0xFF));
  uart_putchar((uint8_t)((sum >> 0x08) & 0xFF));
  uart_putchar((uint8_t)((sum >> 0x00) & 0xFF));
}

void pong(void){
  uart_puts("PONG\r\n");
}

int check_priviledged(user_t user) { 
  return user == USER_SYSTEM_PRIVILEDGES; 
}

__attribute__((optimize("O0")))
void reset_counter(void){
  invalid_counter = 0;
}

int main(void) {
    // Initialize UART
    uart_init();
    _delay_ms(200);
    
    welcome();
    
    // Initialize trigger pin (PD3)
    DDRD |= _BV(DDD3);     // Set as output
    PORTD &= ~_BV(PORTD3); // Set low
    
    current_user = USER_NO_PRIVILEDGES;
    initialize_password();
    load_seed();
    invalid_counter = 0;
    
    // Main loop
    while (1) {
        if (uart_available()) {
            uint8_t cmd = uart_getchar();
            switch (cmd) {
                case CMD_HELP:
                    help();
                    break;
                case CMD_WHOAMI:
                    whoami();
                    break;
                case CMD_AUTHORIZE:
                    authorize();
                    break;
                case CMD_READ_SECURE_MEMORY:
                    read_secure_memory();
                    break;
                case CMD_TRIGGER:
                    trigger();
                    break;
                case CMD_COMPUTE_SUM:
                    compute_sum();
                    break;
                case CMD_PING:
                    pong();
                    break;
                case CMD_RESET_COUNTER:
                    reset_counter();
                    break;
            }
        }
    }
    
    return 0;
}