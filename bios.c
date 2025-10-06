/*
 * Basic BIOS in C for Ben Eater's Breadboard 6502 Computer
 * Demonstrates mixing C and assembly for system programming
 */

#include <stdint.h>
#include <stdbool.h>

/* Hardware addresses for Ben Eater's breadboard computer */
#define PORTB  (*(volatile uint8_t*)0x6000)  /* VIA Port B */
#define PORTA  (*(volatile uint8_t*)0x6001)  /* VIA Port A */
#define DDRB   (*(volatile uint8_t*)0x6002)  /* Data Direction B */
#define DDRA   (*(volatile uint8_t*)0x6003)  /* Data Direction A */

/* LCD Control bits (connected to Port B) */
#define E   0x80    /* Enable bit */
#define RW  0x40    /* Read/Write bit */
#define RS  0x20    /* Register Select bit */

/* Function prototypes */
void lcd_init(void);
void lcd_instruction(uint8_t instruction);
void lcd_print_char(char c);
void lcd_print_string(const char* str);
void delay(uint16_t cycles);
void system_init(void);

/* Simple delay function */
void delay(uint16_t cycles)
{
    volatile uint16_t i;
    for (i = 0; i < cycles; i++) {
        /* Just waste time */
    }
}

/* Initialize the LCD display */
void lcd_init(void)
{
    /* Wait for LCD power-up */
    delay(50000);
    
    /* Set up VIA for LCD control */
    DDRB = 0xFF;        /* Port B all outputs (LCD control) */
    DDRA = 0xF0;        /* Upper 4 bits of Port A as outputs (LCD data) */
    
    /* Initialize LCD in 4-bit mode */
    lcd_instruction(0x03);  /* 8-bit mode */
    delay(5000);
    lcd_instruction(0x03);  /* 8-bit mode */  
    delay(1000);
    lcd_instruction(0x02);  /* 4-bit mode */
    delay(1000);
    
    /* Configure LCD */
    lcd_instruction(0x28);  /* Function set: 4-bit, 2-line, 5x8 */
    lcd_instruction(0x0E);  /* Display on, cursor on, blink off */
    lcd_instruction(0x06);  /* Entry mode: increment, no shift */
    lcd_instruction(0x01);  /* Clear display */
    
    delay(5000);
}

/* Send instruction to LCD (4-bit mode) */
void lcd_instruction(uint8_t instruction)
{
    /* Send upper 4 bits */
    PORTA = instruction & 0xF0;
    PORTB = 0;           /* RS=0 (instruction), E=0 */
    PORTB = E;           /* Set Enable */
    PORTB = 0;           /* Clear Enable */
    
    /* Send lower 4 bits */
    PORTA = (instruction << 4) & 0xF0;
    PORTB = 0;           /* RS=0 (instruction), E=0 */
    PORTB = E;           /* Set Enable */
    PORTB = 0;           /* Clear Enable */
    
    delay(1000);         /* Wait for LCD to process */
}

/* Print a character to the LCD */
void lcd_print_char(char c)
{
    /* Send upper 4 bits */
    PORTA = c & 0xF0;
    PORTB = RS;          /* RS=1 (data), E=0 */
    PORTB = RS | E;      /* Set Enable */
    PORTB = RS;          /* Clear Enable, keep RS */
    
    /* Send lower 4 bits */
    PORTA = (c << 4) & 0xF0;
    PORTB = RS;          /* RS=1 (data), E=0 */
    PORTB = RS | E;      /* Set Enable */
    PORTB = RS;          /* Clear Enable, keep RS */
    
    delay(100);          /* Wait for LCD to process */
}

/* Print a null-terminated string to the LCD */
void lcd_print_string(const char* str)
{
    while (*str) {
        lcd_print_char(*str);
        str++;
    }
}

/* System initialization */
void system_init(void)
{
    /* Initialize LCD */
    lcd_init();
    
    /* Display welcome message */
    lcd_print_string("Ben's 6502 BIOS");
}

/* Main function - called after system startup */
int main(void)
{
    system_init();
    
    /* Main loop */
    while (1) {
        /* Add your main program logic here */
        /* For now, just loop forever */
    }
    
    return 0;  /* Never reached */
}

/* Interrupt handlers - CC65 style */
#pragma code-name("VECTORS")
void irq_handler(void)
{
    /* Handle IRQ interrupts here */
    /* Add your interrupt handling code */
}

void nmi_handler(void)  
{
    /* Handle NMI interrupts here */
    /* Typically used for critical system events */
}