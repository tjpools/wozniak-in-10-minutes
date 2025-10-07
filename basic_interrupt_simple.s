; Simplified Interrupt-Driven BASIC Interpreter  
; Demonstrates circular buffer and ISR concepts

.pc02                ; Enable 65C02 instruction set

; Hardware addresses (Ben Eater setup)
PORTB = $6000        ; VIA Port B
PORTA = $6001        ; VIA Port A  
DDRB  = $6002        ; Data Direction Register B
DDRA  = $6003        ; Data Direction Register A
PCR   = $600C        ; Peripheral Control Register
IFR   = $600D        ; Interrupt Flag Register  
IER   = $600E        ; Interrupt Enable Register

; LCD Control bits (connected to Port B)
E_BIT  = $80         ; Enable bit
RW_BIT = $40         ; Read/Write bit
RS_BIT = $20         ; Register Select bit

; Memory layout for interrupt system
CIRCULAR_BUFFER = $0200    ; 256-byte circular input buffer
BUFFER_HEAD     = $80      ; Zero page: buffer head pointer
BUFFER_TAIL     = $81      ; Zero page: buffer tail pointer  
BUFFER_COUNT    = $82      ; Zero page: number of chars in buffer
INPUT_FLAGS     = $83      ; Zero page: input system flags

.org $8000
reset:
    ; Initialize CPU
    ldx #$ff
    txs
    cli                ; Enable interrupts
    
    ; Initialize hardware
    jsr via_init
    jsr lcd_init
    jsr buffer_init
    
    ; Show startup message
    jsr print_startup
    
    ; Main loop
    jmp main_loop

; ============================================================================
; VIA INITIALIZATION 
; ============================================================================
via_init:
    ; Set up ports
    lda #$80           ; PA7 output for LCD, others input
    sta DDRA
    lda #$ff           ; All Port B outputs for LCD
    sta DDRB
    
    ; Configure CA1 for keyboard interrupt
    lda #$01           ; CA1 positive edge
    sta PCR
    lda #$82           ; Enable CA1 interrupt  
    sta IER
    rts

; ============================================================================
; BUFFER SYSTEM INITIALIZATION
; ============================================================================
buffer_init:
    lda #0
    sta BUFFER_HEAD
    sta BUFFER_TAIL
    sta BUFFER_COUNT
    sta INPUT_FLAGS
    rts

; ============================================================================
; LCD INITIALIZATION (Simplified)
; ============================================================================
lcd_init:
    ; Simple LCD setup - 4-bit mode
    lda #$00
    sta PORTB          ; Clear control signals
    jsr delay
    
    ; Set 4-bit mode
    lda #$20
    jsr lcd_send_nibble
    jsr delay
    
    ; Display on
    lda #$0C
    jsr lcd_instruction
    
    ; Clear display  
    lda #$01
    jsr lcd_instruction
    
    rts

; Send nibble to LCD
lcd_send_nibble:
    and #$f0           ; Keep upper nibble
    sta PORTA
    lda #$00
    sta PORTB
    lda #E_BIT         ; Pulse enable
    sta PORTB
    lda #$00
    sta PORTB
    rts

; Send instruction to LCD
lcd_instruction:
    pha
    and #$f0           ; Upper nibble
    jsr lcd_send_nibble
    pla
    asl                ; Shift lower nibble up
    asl
    asl
    asl
    jsr lcd_send_nibble
    jsr delay
    rts

; Send character to LCD
lcd_char:
    pha
    and #$f0           ; Upper nibble
    sta PORTA
    lda #RS_BIT        ; Set RS for data
    sta PORTB
    lda #RS_BIT
    ora #E_BIT         ; Pulse enable
    sta PORTB
    lda #RS_BIT
    sta PORTB
    
    pla
    asl                ; Lower nibble
    asl
    asl
    asl
    and #$f0
    sta PORTA
    lda #RS_BIT
    sta PORTB
    lda #RS_BIT
    ora #E_BIT
    sta PORTB
    lda #RS_BIT
    sta PORTB
    lda #$00
    sta PORTB
    jsr delay
    rts

; Simple delay
delay:
    ldx #100
delay_loop:
    dex
    bne delay_loop
    rts

; ============================================================================
; INTERRUPT SERVICE ROUTINE
; ============================================================================
keyboard_isr:
    pha                ; Save A
    
    ; Check if CA1 interrupt
    lda IFR
    and #$02
    beq isr_exit
    
    ; Read keyboard data
    lda PORTA
    and #$7f           ; Mask off PA7
    
    ; Store in buffer if room
    ldx BUFFER_COUNT
    cpx #255
    bcs buffer_full
    
    ldx BUFFER_HEAD
    sta CIRCULAR_BUFFER,x
    inx
    stx BUFFER_HEAD
    inc BUFFER_COUNT
    
    ; Clear interrupt
    lda PORTA          ; Dummy read
    
buffer_full:
isr_exit:
    pla
    rti

; ============================================================================
; MAIN LOOP - Non-blocking
; ============================================================================
main_loop:
    ; Check for input
    jsr check_input
    
    ; Other processing could go here
    ; - Update displays
    ; - Run background tasks  
    ; - Handle timers
    
    jmp main_loop

check_input:
    lda BUFFER_COUNT
    beq no_input       ; No characters available
    
    ; Get character from buffer
    ldx BUFFER_TAIL
    lda CIRCULAR_BUFFER,x
    inx
    stx BUFFER_TAIL
    dec BUFFER_COUNT
    
    ; Echo character to LCD
    jsr lcd_char
    
    ; Check for Enter (carriage return)
    cmp #$0d
    beq handle_command
    
no_input:
    rts

handle_command:
    ; For demo, just print "OK"
    lda #'O'
    jsr lcd_char
    lda #'K'
    jsr lcd_char
    lda #$0d           ; New line
    jsr lcd_char
    rts

; ============================================================================
; STARTUP MESSAGE
; ============================================================================
print_startup:
    ldx #0
startup_loop:
    lda startup_msg,x
    beq startup_done
    jsr lcd_char
    inx
    jmp startup_loop
startup_done:
    rts

startup_msg:
    .byte "BASIC v2.0>", 0

; ============================================================================
; INTERRUPT VECTORS
; ============================================================================
.org $FFFA
    .word keyboard_isr ; NMI vector
    .word reset        ; Reset vector
    .word keyboard_isr ; IRQ vector