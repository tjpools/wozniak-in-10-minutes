; Enhanced BASIC Interpreter with Multiple Commands
; Supports PRINT, CLEAR, HELP, and multiple string outputs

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
LINE_BUFFER = $0300  ; Input line buffer
COMMAND_COUNT = $80  ; Zero page: current command index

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
    
    ; Print startup banner
    jsr print_banner
    
    ; Initialize command counter
    lda #0
    sta COMMAND_COUNT
    
    ; Start BASIC interpreter
    jmp basic_demo_loop

; Print startup banner
print_banner:
    ldx #0
banner_loop:
    lda banner_msg,x
    beq banner_done
    jsr lcd_write_char
    inx
    jmp banner_loop
banner_done:
    jsr lcd_newline
    rts

; Enhanced BASIC demo loop with multiple commands
basic_demo_loop:
    ; Show prompt
    lda #'>'
    jsr lcd_write_char
    lda #' '
    jsr lcd_write_char
    
    ; Get current command to execute
    lda COMMAND_COUNT
    cmp #TOTAL_COMMANDS
    bcc execute_next_command
    
    ; Reset to first command after cycling through all
    lda #0
    sta COMMAND_COUNT
    
execute_next_command:
    ; Execute command based on COMMAND_COUNT
    lda COMMAND_COUNT
    asl              ; Multiply by 2 for word table
    tax
    
    ; Get command handler address from table
    lda command_table,x
    sta $FE          ; Store low byte in zero page
    lda command_table+1,x  
    sta $FF          ; Store high byte in zero page
    
    ; Call the command handler
    jsr call_via_pointer
    
    ; Increment command counter
    inc COMMAND_COUNT
    
    ; Pause between commands
    jsr long_delay
    jsr long_delay
    
    ; Clear screen and continue
    jsr clear_screen
    jmp basic_demo_loop

; Call subroutine via pointer in $FE/$FF
call_via_pointer:
    jmp ($00FE)      ; Indirect jump through zero page pointer

; Command implementations
cmd_print_hello:
    jsr print_command_name
    ldx #0
hello_loop:
    lda hello_msg,x
    beq hello_done
    jsr lcd_write_char
    inx
    jmp hello_loop
hello_done:
    rts

cmd_print_world:
    jsr print_command_name
    ldx #0
world_loop:
    lda world_msg,x
    beq world_done
    jsr lcd_write_char
    inx
    jmp world_loop
world_done:
    rts

cmd_print_basic:
    jsr print_command_name
    ldx #0
basic_loop:
    lda basic_msg,x
    beq basic_done
    jsr lcd_write_char
    inx
    jmp basic_loop
basic_done:
    rts

cmd_print_6502:
    jsr print_command_name
    ldx #0
cpu_loop:
    lda cpu_msg,x
    beq cpu_done
    jsr lcd_write_char
    inx
    jmp cpu_loop
cpu_done:
    rts

cmd_help:
    jsr print_command_name
    ldx #0
help_loop:
    lda help_msg,x
    beq help_done
    jsr lcd_write_char
    inx
    jmp help_loop
help_done:
    rts

; Print the actual command being executed
print_command_name:
    lda COMMAND_COUNT
    asl              ; Multiply by 2 for word table
    tax
    
    ; Get command name address
    lda command_names,x
    sta $FC
    lda command_names+1,x
    sta $FD
    
    ; Print command name
    ldy #0
name_loop:
    lda ($FC),y
    beq name_done
    jsr lcd_write_char
    iny
    jmp name_loop
name_done:
    jsr lcd_newline
    rts

; LCD utility functions
lcd_newline:
    lda #$C0         ; Move to second line
    jsr lcd_instruction
    rts

clear_screen:
    lda #$01         ; Clear display command
    jsr lcd_instruction
    jsr lcd_delay_long
    rts

; LCD initialization (4-bit mode)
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
    
    ; Display on, cursor off, blink off
    lda #$0c
    jsr lcd_4bit_init
    
    ; Entry mode set: increment, no shift
    lda #$06
    jsr lcd_4bit_init
    
    ; Clear display
    lda #$01
    jsr lcd_4bit_init
    
    rts

; Send 4-bit initialization command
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
    and #$f0
    sta PORTA        ; Send lower nibble
    lda #$00
    sta PORTB        ; Clear control bits
    lda #E           ; Set enable bit
    sta PORTB
    lda #$00
    sta PORTB        ; Clear enable bit
    
    pla
    jsr lcd_delay
    rts

; Send instruction to LCD (4-bit mode)
lcd_instruction:
    pha
    and #$f0         ; Upper nibble first
    sta PORTA
    lda #$00         ; RS=0 (instruction), RW=0 (write)
    sta PORTB
    lda #E           ; Pulse enable
    sta PORTB
    lda #$00
    sta PORTB
    
    pla
    pha
    asl              ; Lower nibble
    asl
    asl
    asl
    and #$f0
    sta PORTA
    lda #$00
    sta PORTB
    lda #E
    sta PORTB
    lda #$00
    sta PORTB
    
    pla
    jsr lcd_delay
    rts

; Write character to LCD (4-bit mode)
lcd_write_char:
    pha
    and #$f0         ; Upper nibble first
    sta PORTA
    lda #RS          ; RS=1 (data), RW=0 (write)
    sta PORTB
    lda #(RS | E)    ; Pulse enable
    sta PORTB
    lda #RS
    sta PORTB
    
    pla
    pha
    asl              ; Lower nibble
    asl
    asl
    asl
    and #$f0
    sta PORTA
    lda #RS
    sta PORTB
    lda #(RS | E)
    sta PORTB
    lda #RS
    sta PORTB
    
    pla
    jsr lcd_delay
    rts

; Delay routines
lcd_delay:
    ldx #200
lcd_delay_loop:
    dex
    bne lcd_delay_loop
    rts

lcd_delay_long:
    ldy #5
lcd_delay_long_outer:
    ldx #200
lcd_delay_long_inner:
    dex
    bne lcd_delay_long_inner
    dey
    bne lcd_delay_long_outer
    rts

long_delay:
    ldy #20
long_outer:
    ldx #255
long_inner:
    dex
    bne long_inner
    dey
    bne long_outer
    rts

; Data tables
TOTAL_COMMANDS = 5   ; Number of commands in our demo

; Command handler addresses
command_table:
    .word cmd_print_hello
    .word cmd_print_world  
    .word cmd_print_basic
    .word cmd_print_6502
    .word cmd_help

; Command name addresses
command_names:
    .word cmd_name_hello
    .word cmd_name_world
    .word cmd_name_basic
    .word cmd_name_6502
    .word cmd_name_help

; Command name strings
cmd_name_hello:
    .byte "PRINT HELLO", 0
cmd_name_world:
    .byte "PRINT WORLD", 0
cmd_name_basic:
    .byte "PRINT BASIC", 0
cmd_name_6502:
    .byte "PRINT 6502", 0
cmd_name_help:
    .byte "HELP", 0

; Message strings
banner_msg:
    .byte "6502 BASIC v3.0", 0

hello_msg:
    .byte "HELLO!", 0

world_msg:
    .byte "WORLD!", 0

basic_msg:
    .byte "BASIC RULES!", 0

cpu_msg:
    .byte "6502 FOREVER!", 0

help_msg:
    .byte "CMDS: PRINT HELP", 0

; Interrupt vectors
.org $FFFA
    .word reset      ; NMI vector
    .word reset      ; Reset vector
    .word reset      ; IRQ vector