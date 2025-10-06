; Basic BIOS for Ben Eater's Breadboard 65C02 Computer
; This provides fundamental system initialization and I/O routines

.pc02                ; Enable 65C02 instruction set

; Hardware addresses (typical Ben Eater setup)
PORTB = $6000        ; VIA Port B
PORTA = $6001        ; VIA Port A  
DDRB  = $6002        ; Data Direction Register B
DDRA  = $6003        ; Data Direction Register A

; LCD Control bits (connected to Port B)
E  = %10000000       ; Enable bit
RW = %01000000       ; Read/Write bit  
RS = %00100000       ; Register Select bit

    .org $8000       ; ROM starts at $8000

; System initialization
reset:
    ldx #$ff         ; Initialize stack pointer
    txs
    
    cli              ; Clear interrupt flag
    
    ; Initialize VIA 6522
    lda #%11111111   ; Set Port B as output (LCD control)
    sta DDRB
    lda #%11110000   ; Set upper 4 bits of Port A as output (LCD data)
    sta DDRA
    
    ; Initialize LCD display
    jsr lcd_init
    
    ; Display welcome message
    ldx #0
welcome_loop:
    lda welcome_msg,x
    beq main_loop    ; If zero terminator, done
    jsr print_char
    inx
    jmp welcome_loop

; Main program loop
main_loop:
    jmp main_loop    ; Infinite loop - wait for interrupts or input

; LCD Initialization routine
lcd_init:
    ; Wait for LCD to power up
    lda #$00
    jsr lcd_delay_long
    
    ; Set 4-bit mode
    lda #%00000011   ; 8-bit mode command
    jsr lcd_instruction
    jsr lcd_delay
    
    lda #%00000011   ; 8-bit mode command (repeat)
    jsr lcd_instruction  
    jsr lcd_delay
    
    lda #%00000010   ; 4-bit mode command
    jsr lcd_instruction
    jsr lcd_delay
    
    ; Configure LCD settings
    lda #%00101000   ; Function set: 4-bit, 2-line, 5x8 font
    jsr lcd_instruction
    
    lda #%00001110   ; Display control: display on, cursor on, blink off
    jsr lcd_instruction
    
    lda #%00000110   ; Entry mode: increment, no shift
    jsr lcd_instruction
    
    lda #%00000001   ; Clear display
    jsr lcd_instruction
    
    rts

; Send instruction to LCD (4-bit mode)
lcd_instruction:
    pha              ; Save A register
    
    ; Send upper 4 bits
    and #%11110000   ; Mask upper 4 bits
    sta PORTA        ; Output to LCD data lines
    lda #0           ; Clear RS (instruction mode)
    sta PORTB
    lda #E           ; Set Enable bit
    sta PORTB
    lda #0           ; Clear Enable bit
    sta PORTB
    
    ; Send lower 4 bits
    pla              ; Restore A register
    pha              ; Save it again
    asl              ; Shift left 4 times to move
    asl              ; lower 4 bits to upper position
    asl
    asl
    and #%11110000   ; Mask upper 4 bits
    sta PORTA        ; Output to LCD data lines
    lda #0           ; Clear RS (instruction mode)
    sta PORTB
    lda #E           ; Set Enable bit
    sta PORTB
    lda #0           ; Clear Enable bit
    sta PORTB
    
    pla              ; Restore A register
    jsr lcd_delay    ; Wait for LCD to process
    rts

; Send character to LCD (4-bit mode)
print_char:
    pha              ; Save A register
    
    ; Send upper 4 bits
    and #%11110000   ; Mask upper 4 bits
    sta PORTA        ; Output to LCD data lines
    lda #RS          ; Set RS (data mode)
    sta PORTB
    lda #(RS | E)    ; Set RS and Enable bits
    sta PORTB
    lda #RS          ; Clear Enable, keep RS
    sta PORTB
    
    ; Send lower 4 bits
    pla              ; Restore A register
    pha              ; Save it again
    asl              ; Shift left 4 times
    asl
    asl
    asl
    and #%11110000   ; Mask upper 4 bits
    sta PORTA        ; Output to LCD data lines
    lda #RS          ; Set RS (data mode)
    sta PORTB
    lda #(RS | E)    ; Set RS and Enable bits
    sta PORTB
    lda #RS          ; Clear Enable, keep RS
    sta PORTB
    
    pla              ; Restore A register
    jsr lcd_delay    ; Wait for LCD to process
    rts

; Delay routines for LCD timing (using 65C02 instructions)
lcd_delay:
    pha              ; Save A
    lda #$ff         ; Short delay
lcd_delay_loop:
    nop
    dea              ; Decrement A (65C02 instruction)
    bne lcd_delay_loop
    pla              ; Restore A
    rts

lcd_delay_long:
    pha              ; Save A
    lda #$ff         ; Long delay for initialization
lcd_delay_long_outer:
    pha
    lda #$ff
lcd_delay_long_inner:
    nop
    dea              ; Decrement A (65C02 instruction)
    bne lcd_delay_long_inner
    pla
    dea              ; Decrement A (65C02 instruction)
    bne lcd_delay_long_outer
    pla              ; Restore A
    rts

; Print a null-terminated string
print_string:
    pha              ; Save A
    txa              ; Save X
    pha
print_string_loop:
    lda $00,x        ; Load character from string
    beq print_string_done
    jsr print_char
    inx
    jmp print_string_loop
print_string_done:
    pla              ; Restore X
    tax
    pla              ; Restore A
    rts

; Welcome message
welcome_msg:
    .asciiz "Ben's 6502 BIOS"

; Interrupt handlers (minimal for now)
irq:
    ; Save registers
    pha
    txa
    pha
    tya
    pha
    
    ; Handle interrupt (add your code here)
    
    ; Restore registers
    pla
    tay
    pla
    tax
    pla
    
    rti              ; Return from interrupt

nmi:
    ; Non-maskable interrupt handler
    rti              ; Just return for now

; Padding to fill ROM space (optional - helps with debugging)
    .res $fffa-*     ; Fill to vector table

; 6502 Vector table (required at end of ROM)
    .word nmi        ; $FFFA-$FFFB: NMI vector
    .word reset      ; $FFFC-$FFFD: Reset vector  
    .word irq        ; $FFFE-$FFFF: IRQ vector