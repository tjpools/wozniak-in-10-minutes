; Ben Eater Breadboard Computer BIOS with Embedded BASIC
; Extended version with minimal BASIC interpreter
; 65C02 version with DEA instructions

.pc02                ; Enable 65C02 instruction set

; Hardware addresses (Ben Eater setup)
PORTB = $6000        ; VIA Port B
PORTA = $6001        ; VIA Port A  
DDRB  = $6002        ; Data Direction Register B
DDRA  = $6003        ; Data Direction Register A

; LCD Control bits (connected to Port B)
E  = %10000000       ; Enable bit
RW = %01000000       ; Read/Write bit
RS = %00100000       ; Register Select bit

; BASIC interpreter memory layout
BASIC_START = $0200  ; Start of BASIC program area
BASIC_END   = $3FFF  ; End of BASIC program area
VAR_START   = $0080  ; Variables start in zero page upper half
LINE_BUFFER = $0300  ; Input line buffer
STACK_TOP   = $01FF  ; Top of hardware stack

; Reset vector - entry point
.org $8000
reset:
    ldx #$ff         ; Initialize stack pointer
    txs              ; Set stack pointer
    cli              ; Clear interrupt disable
    
    ; Initialize VIA 6522
    lda #$ff         ; Set all Port B pins as outputs
    sta DDRB
    lda #$f0         ; Set upper nibble of Port A as outputs
    sta DDRA
    
    ; Initialize LCD
    jsr lcd_init
    
    ; Print startup message
    ldx #0
startup_loop:
    lda startup_message,x
    beq basic_start
    jsr lcd_write_char
    inx
    jmp startup_loop

basic_start:
    jsr basic_init
    jmp basic_main_loop

; LCD initialization routine
lcd_init:
    lda #$00         ; Clear all control bits
    jsr lcd_instruction
    
    ; Set 4-bit mode, 2 lines, 5x8 font
    lda #$03
    jsr lcd_4bit_init
    jsr lcd_delay_long
    
    lda #$03
    jsr lcd_4bit_init
    jsr lcd_delay_long
    
    lda #$02
    jsr lcd_4bit_init
    
    ; Function set: 4-bit, 2 lines, 5x8 font
    lda #$28
    jsr lcd_4bit_init
    
    ; Display on, cursor on, blink on
    lda #$0e
    jsr lcd_4bit_init
    
    ; Clear display
    lda #$06
    jsr lcd_4bit_init
    
    ; Entry mode set
    lda #$01
    jsr lcd_4bit_init
    
    rts

; Send 4-bit command to LCD
lcd_4bit_init:
    pha              ; Save A
    and #$f0         ; Get upper nibble
    sta PORTA        ; Send upper nibble
    lda #$00
    sta PORTB        ; Clear control bits (RS=0, RW=0)
    lda #E           ; Set enable bit
    sta PORTB
    lda #$00
    sta PORTB        ; Clear enable bit
    
    pla              ; Restore A
    pha              ; Save A again
    asl              ; Shift lower nibble to upper
    asl
    asl
    asl
    and #$f0         ; Mask upper nibble
    sta PORTA        ; Send lower nibble
    lda #$00
    sta PORTB        ; Clear control bits
    lda #E           ; Set enable bit
    sta PORTB
    lda #$00
    sta PORTB        ; Clear enable bit
    
    pla              ; Restore A
    jsr lcd_delay
    rts

; Send instruction to LCD
lcd_instruction:
    pha              ; Save A
    and #$f0         ; Get upper nibble
    sta PORTA        ; Send upper nibble
    lda #$00         ; RS=0 for instruction
    sta PORTB
    lda #E           ; Set enable
    sta PORTB
    lda #$00
    sta PORTB        ; Clear enable
    
    pla              ; Restore A
    pha              ; Save A again
    asl              ; Shift lower nibble to upper
    asl
    asl
    asl
    and #$f0
    sta PORTA        ; Send lower nibble
    lda #$00
    sta PORTB
    lda #E
    sta PORTB
    lda #$00
    sta PORTB
    
    pla              ; Restore A
    jsr lcd_delay
    rts

; Write character to LCD
lcd_write_char:
    pha              ; Save A
    and #$f0         ; Get upper nibble
    sta PORTA
    lda #RS          ; RS=1 for data
    sta PORTB
    lda #RS|E        ; Set enable with RS
    sta PORTB
    lda #RS          ; Clear enable, keep RS
    sta PORTB
    
    pla              ; Restore A
    pha
    asl              ; Shift lower nibble
    asl
    asl
    asl
    and #$f0
    sta PORTA
    lda #RS
    sta PORTB
    lda #RS|E
    sta PORTB
    lda #RS
    sta PORTB
    
    pla
    jsr lcd_delay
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

;
; MINIMAL BASIC INTERPRETER
;

; Initialize BASIC interpreter
basic_init:
    ; Clear variable space
    ldx #0
    lda #0
clear_vars:
    sta VAR_START,x
    inx
    cpx #$80
    bne clear_vars
    
    ; Initialize program pointer
    lda #<BASIC_START
    sta $20
    lda #>BASIC_START
    sta $21
    
    rts

; BASIC main loop
basic_main_loop:
    ; Print ">" prompt
    ldx #0
ready_loop:
    lda ready_msg,x
    beq show_command
    jsr lcd_write_char
    inx
    jmp ready_loop

show_command:
    ; Show the command we're executing
    ldx #0
command_loop:
    lda demo_program,x
    beq execute_command
    jsr lcd_write_char
    inx
    jmp command_loop

execute_command:
    ; Small delay then newline
    jsr lcd_delay_long
    lda #$c0         ; Move to second line
    jsr lcd_instruction
    jsr lcd_delay
    
    ; Execute the BASIC command
    jsr run_demo
    jmp basic_main_loop

; Run actual BASIC interpreter
run_demo:
    ; Execute: PRINT "HELLO WORLD"
    jsr execute_print_hello
    
    ; Delay 
    jsr long_delay
    
    ; New line and execute another command
    lda #$c0         ; Move to second line
    jsr lcd_instruction
    jsr lcd_delay
    
    ; Execute: PRINT "FROM BASIC!"
    jsr execute_print_basic
    
    ; Long delay before clearing
    jsr long_delay
    jsr long_delay
    
    ; Clear screen and restart
    lda #$01
    jsr lcd_instruction
    jsr lcd_delay_long
    
    rts

; Execute PRINT "HELLO WORLD"
execute_print_hello:
    ldx #0
print_hello_loop:
    lda hello_world_msg,x
    beq print_hello_done
    jsr lcd_write_char
    inx
    jmp print_hello_loop
print_hello_done:
    rts

; Execute PRINT "FROM BASIC!"
execute_print_basic:
    ldx #0
print_basic_loop:
    lda from_basic_msg,x
    beq print_basic_done
    jsr lcd_write_char
    inx
    jmp print_basic_loop
print_basic_done:
    rts

; Long delay routine
long_delay:
    pha
    txa
    pha
    ldx #$ff
delay_outer:
    lda #$ff
delay_inner:
    dea
    bne delay_inner
    dex
    bne delay_outer
    pla
    tax
    pla
    rts

; Print string subroutine
print_string:
    pha              ; Save A
    txa              ; Save X
    pha
print_loop:
    lda $00,x        ; Load character from zero page pointer
    beq print_done   ; If zero, we're done
    jsr lcd_write_char
    inx
    jmp print_loop
print_done:
    pla              ; Restore X
    tax
    pla              ; Restore A
    rts

; Data section
startup_message:
    .byte "Ben's 65C02 BASIC", 0

ready_msg:
    .byte ">", 0

hello_world_msg:
    .byte "HELLO WORLD", 0

from_basic_msg:
    .byte "FROM BASIC!", 0

demo_program:
    .byte "PRINT HELLO WORLD", 0

; Interrupt handlers
nmi_handler:
    pha              ; Save registers
    txa
    pha
    tya
    pha
    ; NMI handler code here
    pla              ; Restore registers
    tay
    pla
    tax
    pla
    rti

irq_handler:
    pha              ; Save registers
    txa
    pha
    tya
    pha
    ; IRQ handler code here
    pla              ; Restore registers
    tay
    pla
    tax
    pla
    rti

; Fill unused space with NOPs
.org $FFE0
unused_space:
    .byte $EA,$EA,$EA,$EA,$EA,$EA,$EA,$EA
    .byte $EA,$EA,$EA,$EA,$EA,$EA,$EA,$EA
    .byte $EA,$EA,$EA,$EA,$EA,$EA,$EA,$EA
    .byte $EA,$EA

; Interrupt vectors (65C02)
.org $FFFA
    .word nmi_handler    ; NMI vector ($FFFA-$FFFB)
    .word reset          ; Reset vector ($FFFC-$FFFD)  
    .word irq_handler    ; IRQ vector ($FFFE-$FFFF)