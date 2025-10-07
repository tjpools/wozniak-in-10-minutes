; Hello World Circular Buffer Test
; This program demonstrates writing "HELLO WORLD" to the circular buffer
; and reading it back to verify the buffer works correctly

; Hardware addresses (Ben Eater setup)
PORTB = $6000        ; VIA Port B
PORTA = $6001        ; VIA Port A  
DDRB  = $6002        ; Data Direction Register B
DDRA  = $6003        ; Data Direction Register A

; LCD Control bits (connected to Port B)
E  = %10000000       ; Enable bit
RW = %01000000       ; Read/Write bit
RS = %00100000       ; Register Select bit

; Zero page locations for buffer management
BUFFER_HEAD = $10    ; Head pointer (write position)
BUFFER_TAIL = $11    ; Tail pointer (read position)
BUFFER_COUNT = $12   ; Number of bytes in buffer
TEMP_CHAR = $13      ; Temporary character storage

; Circular buffer location
BUFFER_START = $0200
BUFFER_END = $02FF
BUFFER_SIZE = $FF    ; 255 bytes (max for 8-bit counter)

; LCD control
LCD_DATA = PORTA
LCD_CTRL = PORTB

.org $8000

reset:
    ; Initialize system
    ldx #$FF
    txs              ; Set stack pointer
    
    ; Initialize VIA for LCD (4-bit mode)
    lda #$FF
    sta DDRA         ; Port A output (LCD data)
    lda #$E0
    sta DDRB         ; Port B bits 5-7 output (LCD control)
    
    ; Initialize LCD
    jsr lcd_init
    
    ; Initialize circular buffer
    jsr buffer_init
    
    ; Display startup message
    lda #<startup_msg
    sta $20
    lda #>startup_msg
    sta $21
    jsr lcd_print_string
    
    ; Small delay
    jsr delay_long
    
    ; Show disassembly mode message
    jsr lcd_clear
    lda #<disasm_mode_msg
    sta $20
    lda #>disasm_mode_msg
    sta $21
    jsr lcd_print_string
    jsr delay_long
    
    ; Show buffer init disassembly
    jsr show_buffer_init_instructions
    
    ; Clear LCD and show test message
    jsr lcd_clear
    lda #<test_msg
    sta $20
    lda #>test_msg
    sta $21
    jsr lcd_print_string
    jsr delay_long
    
    ; Write "HELLO WORLD" to circular buffer
    jsr write_hello_world
    
    ; Small delay
    jsr delay_long
    
    ; Clear LCD and prepare to read from buffer
    jsr lcd_clear
    lda #<read_msg
    sta $20
    lda #>read_msg
    sta $21
    jsr lcd_print_string
    
    ; Small delay
    jsr delay_short
    
    ; Read and display from circular buffer
    jsr read_and_display
    
    ; Main loop - just wait
main_loop:
    jmp main_loop

; Initialize circular buffer
buffer_init:
    lda #0
    sta BUFFER_HEAD   ; Head starts at 0
    sta BUFFER_TAIL   ; Tail starts at 0
    sta BUFFER_COUNT  ; Buffer empty
    rts

; Write "HELLO WORLD" string to circular buffer
write_hello_world:
    ldy #0
write_loop:
    ; Show the assembly instructions for this operation
    jsr show_write_instructions
    
    lda hello_string,y
    beq write_done     ; End of string (null terminator)
    
    ; Show the character being written
    pha
    jsr lcd_clear
    lda #<char_being_written
    sta $20
    lda #>char_being_written
    sta $21
    jsr lcd_print_string
    pla
    pha
    jsr lcd_print_char
    jsr delay_medium
    pla
    
    jsr buffer_write   ; Write character to buffer
    iny
    jmp write_loop
write_done:
    rts

; Write a character to the circular buffer
; Input: A = character to write
buffer_write:
    pha               ; Save character
    
    ; Check if buffer is full
    lda BUFFER_COUNT
    cmp #BUFFER_SIZE
    beq buffer_full   ; Buffer full, skip write
    
    ; Calculate write position: BUFFER_START + BUFFER_HEAD
    lda BUFFER_HEAD
    clc
    adc #<BUFFER_START
    sta $22
    lda #>BUFFER_START
    adc #0
    sta $23
    
    ; Write character to buffer
    pla               ; Restore character
    sta ($22)         ; Write to buffer location
    
    ; Update head pointer (with wrap-around)
    inc BUFFER_HEAD
    
    ; Increment count
    inc BUFFER_COUNT
    rts

buffer_full:
    pla               ; Restore stack
    rts

; Read a character from the circular buffer
; Output: A = character read, C = 1 if buffer empty
buffer_read:
    ; Check if buffer is empty
    lda BUFFER_COUNT
    beq buffer_empty
    
    ; Calculate read position: BUFFER_START + BUFFER_TAIL
    lda BUFFER_TAIL
    clc
    adc #<BUFFER_START
    sta $22
    lda #>BUFFER_START
    adc #0
    sta $23
    
    ; Read character from buffer
    lda ($22)
    pha               ; Save character
    
    ; Update tail pointer (with wrap-around)
    inc BUFFER_TAIL
    
    ; Decrement count
    dec BUFFER_COUNT
    
    pla               ; Restore character
    clc               ; Clear carry (success)
    rts

buffer_empty:
    sec               ; Set carry (empty)
    rts

; Read from buffer and display on LCD
read_and_display:
    jsr lcd_clear
    
read_display_loop:
    jsr buffer_read
    bcs read_done     ; Buffer empty (carry set)
    
    ; Display character on LCD
    jsr lcd_print_char
    
    ; Small delay between characters
    jsr delay_short
    jmp read_display_loop
    
read_done:
    rts

; LCD initialization (4-bit mode)
lcd_init:
    ; Wait for LCD power-up
    jsr delay_long
    
    ; Initialize 4-bit mode
    lda #$03
    jsr lcd_nibble
    jsr delay_short
    
    lda #$03
    jsr lcd_nibble
    jsr delay_short
    
    lda #$03
    jsr lcd_nibble
    jsr delay_short
    
    lda #$02
    jsr lcd_nibble
    jsr delay_short
    
    ; Function set: 4-bit, 2-line, 5x8 font
    lda #$28
    jsr lcd_command
    
    ; Display on, cursor off, blink off
    lda #$0C
    jsr lcd_command
    
    ; Entry mode: increment, no shift
    lda #$06
    jsr lcd_command
    
    ; Clear display
    jsr lcd_clear
    
    rts

; Send command to LCD
lcd_command:
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    jsr lcd_nibble_cmd
    pla
    and #$0F
    jsr lcd_nibble_cmd
    rts

; Send data to LCD
lcd_print_char:
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    jsr lcd_nibble_data
    pla
    and #$0F
    jsr lcd_nibble_data
    rts

; Send nibble as command
lcd_nibble_cmd:
    sta LCD_DATA
    lda #$00        ; RS=0, E=0
    sta LCD_CTRL
    lda #$20        ; E=1
    sta LCD_CTRL
    jsr delay_short
    lda #$00        ; E=0
    sta LCD_CTRL
    jsr delay_short
    rts

; Send nibble as data
lcd_nibble_data:
    sta LCD_DATA
    lda #$40        ; RS=1, E=0
    sta LCD_CTRL
    lda #$60        ; RS=1, E=1
    sta LCD_CTRL
    jsr delay_short
    lda #$40        ; RS=1, E=0
    sta LCD_CTRL
    jsr delay_short
    rts

; Send nibble (lower level)
lcd_nibble:
    sta LCD_DATA
    lda #$00
    sta LCD_CTRL
    lda #$20
    sta LCD_CTRL
    jsr delay_short
    lda #$00
    sta LCD_CTRL
    jsr delay_short
    rts

; Clear LCD
lcd_clear:
    lda #$01
    jsr lcd_command
    jsr delay_long
    rts

; Print string pointed to by $20/$21
lcd_print_string:
    ldy #0
print_string_loop:
    lda ($20),y
    beq print_string_done
    jsr lcd_print_char
    iny
    jmp print_string_loop
print_string_done:
    rts

; Delay routines
delay_long:
    ldx #$FF
delay_long_outer:
    ldy #$FF
delay_long_inner:
    dey
    bne delay_long_inner
    dex
    bne delay_long_outer
    rts

delay_short:
    ldx #$10
delay_short_loop:
    dex
    bne delay_short_loop
    rts

; Show buffer initialization instructions
show_buffer_init_instructions:
    ; Show LDA #0
    jsr lcd_clear
    lda #<instr_lda_zero
    sta $20
    lda #>instr_lda_zero
    sta $21
    jsr lcd_print_string
    jsr delay_medium
    
    ; Show STA BUFFER_HEAD
    jsr lcd_clear
    lda #<instr_sta_head
    sta $20
    lda #>instr_sta_head
    sta $21
    jsr lcd_print_string
    jsr delay_medium
    
    ; Show STA BUFFER_TAIL
    jsr lcd_clear
    lda #<instr_sta_tail
    sta $20
    lda #>instr_sta_tail
    sta $21
    jsr lcd_print_string
    jsr delay_medium
    
    ; Show STA BUFFER_COUNT
    jsr lcd_clear
    lda #<instr_sta_count
    sta $20
    lda #>instr_sta_count
    sta $21
    jsr lcd_print_string
    jsr delay_medium
    
    rts

; Show buffer write instructions during character writing
show_write_instructions:
    ; Show LDA hello_string,Y
    jsr lcd_clear
    lda #<instr_lda_string
    sta $20
    lda #>instr_lda_string
    sta $21
    jsr lcd_print_string
    jsr delay_short
    
    ; Show JSR buffer_write
    jsr lcd_clear
    lda #<instr_jsr_write
    sta $20
    lda #>instr_jsr_write
    sta $21
    jsr lcd_print_string
    jsr delay_short
    
    ; Show STA ($22)
    jsr lcd_clear
    lda #<instr_sta_indirect
    sta $20
    lda #>instr_sta_indirect
    sta $21
    jsr lcd_print_string
    jsr delay_short
    
    ; Show INC BUFFER_HEAD
    jsr lcd_clear
    lda #<instr_inc_head
    sta $20
    lda #>instr_inc_head
    sta $21
    jsr lcd_print_string
    jsr delay_short
    
    rts

; Enhanced delay for instruction viewing
delay_medium:
    ldx #$40
delay_medium_outer:
    ldy #$FF
delay_medium_inner:
    dey
    bne delay_medium_inner
    dex
    bne delay_medium_outer
    rts

; String data
startup_msg:
    .byte "Buffer+Disasm v2", 0

disasm_mode_msg:
    .byte "6502 ASM Display", 0

; Instruction display strings
instr_lda_zero:
    .byte "LDA #$00", 0

instr_sta_head:
    .byte "STA BUFFER_HEAD", 0

instr_sta_tail:
    .byte "STA BUFFER_TAIL", 0

instr_sta_count:
    .byte "STA BUFFER_COUNT", 0

instr_lda_string:
    .byte "LDA hello_str,Y", 0

instr_jsr_write:
    .byte "JSR buffer_write", 0

instr_sta_indirect:
    .byte "STA ($22) ;@$02xx", 0

instr_inc_head:
    .byte "INC BUFFER_HEAD", 0

char_being_written:
    .byte "WRITE CHAR: ", 0

test_msg:
    .byte "Writing Buffer..", 0

read_msg:
    .byte "Reading Buffer:", 0

hello_string:
    .byte "HELLO WORLD", 0

; Interrupt vectors
.org $FFFA
    .word reset      ; NMI vector
    .word reset      ; Reset vector  
    .word reset      ; IRQ vector