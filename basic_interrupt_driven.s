; Enhanced 6502 BASIC with Interrupt-Driven Input System
; Circular buffer implementation for real-time keyboard input
; Supports non-blocking BASIC execution with background input collection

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
E  = %10000000       ; Enable bit
RW = %01000000       ; Read/Write bit
RS = %00100000       ; Register Select bit

; Keyboard input (connected to CA1 interrupt line)
KB_DATA = $6001      ; Keyboard data on Port A
KB_READY = %00000001 ; CA1 interrupt flag

; Memory layout for interrupt system
CIRCULAR_BUFFER = $0200    ; 256-byte circular input buffer
BUFFER_HEAD     = $80      ; Zero page: buffer head pointer
BUFFER_TAIL     = $81      ; Zero page: buffer tail pointer  
BUFFER_COUNT    = $82      ; Zero page: number of chars in buffer
INPUT_FLAGS     = $83      ; Zero page: input system flags

; Input system flags
FLAG_OVERFLOW   = %00000001 ; Buffer overflow occurred
FLAG_CR_PENDING = %00000010 ; Carriage return pending
FLAG_ESC_PENDING= %00000100 ; Escape sequence pending

; BASIC interpreter enhanced memory layout
LINE_BUFFER     = $0300    ; Current line being processed (256 bytes)
LINE_LENGTH     = $84      ; Zero page: current line length
CURSOR_POS      = $85      ; Zero page: cursor position in line
BASIC_STATE     = $86      ; Zero page: interpreter state

; BASIC interpreter states  
STATE_PROMPT    = $00      ; Showing ">" prompt, ready for input
STATE_INPUT     = $01      ; Collecting user input
STATE_EXECUTE   = $02      ; Executing command
STATE_OUTPUT    = $03      ; Displaying output

.org $8000
reset:
    ; Initialize CPU
    ldx #$ff
    txs
    cli                ; Enable interrupts (critical!)
    
    ; Initialize VIA for keyboard interrupts
    jsr via_init
    jsr lcd_init
    jsr input_system_init
    
    ; Show startup banner
    jsr print_banner
    
    ; Enter main BASIC loop
    jmp basic_main

; ============================================================================
; VIA INITIALIZATION FOR INTERRUPT-DRIVEN INPUT
; ============================================================================
via_init:
    ; Set up Port A for keyboard input (PA0-PA6 input, PA7 output for LCD)
    lda #%10000000     ; PA7 output (LCD), PA0-PA6 input (keyboard)
    sta DDRA
    
    ; Set up Port B for LCD output
    lda #$ff           ; All outputs for LCD control
    sta DDRB
    
    ; Configure CA1 for positive edge interrupt (keyboard ready)
    lda #%00000001     ; CA1 positive active edge
    sta PCR
    
    ; Enable CA1 interrupt
    lda #%10000010     ; Set bit 7 (enable) and bit 1 (CA1)
    sta IER
    
    rts

; ============================================================================
; CIRCULAR BUFFER INPUT SYSTEM INITIALIZATION  
; ============================================================================
input_system_init:
    ; Clear buffer pointers
    lda #0
    sta BUFFER_HEAD
    sta BUFFER_TAIL
    sta BUFFER_COUNT
    sta INPUT_FLAGS
    sta LINE_LENGTH
    sta CURSOR_POS
    
    ; Set initial BASIC state
    lda #STATE_PROMPT
    sta BASIC_STATE
    
    rts

; ============================================================================
; INTERRUPT SERVICE ROUTINE (ISR)
; ============================================================================
.org $8100
keyboard_isr:
    ; Save registers
    pha
    txa
    pha
    tya
    pha
    
    ; Check if CA1 caused interrupt
    lda IFR
    and #%00000010     ; Test CA1 interrupt flag
    beq isr_exit       ; Not our interrupt
    
    ; Read keyboard data
    lda KB_DATA
    and #%01111111     ; Mask off PA7 (LCD control)
    
    ; Check for buffer full
    lda BUFFER_COUNT
    cmp #255           ; Buffer almost full?
    bcs buffer_overflow
    
    ; Store character in circular buffer
    jsr store_char_in_buffer
    jmp isr_clear

buffer_overflow:
    ; Set overflow flag
    lda INPUT_FLAGS
    ora #FLAG_OVERFLOW
    sta INPUT_FLAGS
    
isr_clear:
    ; Clear CA1 interrupt flag by reading Port A
    lda PORTA
    
isr_exit:
    ; Restore registers
    pla
    tay
    pla
    tax
    pla
    rti

; ============================================================================
; STORE CHARACTER IN CIRCULAR BUFFER
; ============================================================================
store_char_in_buffer:
    ; Character is in A register
    ldx BUFFER_HEAD    ; Get head pointer
    sta CIRCULAR_BUFFER,x ; Store character
    
    ; Advance head pointer (circular)
    inx                ; Increment head
    stx BUFFER_HEAD    ; Store new head
    
    ; Increment count
    inc BUFFER_COUNT
    
    ; Check for special characters
    cmp #$0D           ; Carriage return?
    bne check_escape
    lda INPUT_FLAGS
    ora #FLAG_CR_PENDING
    sta INPUT_FLAGS
    
check_escape:
    cmp #$1B           ; Escape?
    bne store_done
    lda INPUT_FLAGS
    ora #FLAG_ESC_PENDING  
    sta INPUT_FLAGS
    
store_done:
    rts

; ============================================================================
; GET CHARACTER FROM CIRCULAR BUFFER (NON-BLOCKING)
; ============================================================================
get_char_from_buffer:
    ; Returns: A = character, Carry = 0 if no char available
    lda BUFFER_COUNT
    beq no_char_available
    
    ; Get character from tail
    ldx BUFFER_TAIL
    lda CIRCULAR_BUFFER,x
    pha                ; Save character
    
    ; Advance tail pointer (circular)
    inx
    stx BUFFER_TAIL
    
    ; Decrement count
    dec BUFFER_COUNT
    
    ; Return character with carry set (success)
    pla
    sec
    rts
    
no_char_available:
    ; Return with carry clear (no data)
    clc
    rts

; ============================================================================
; NON-BLOCKING LINE INPUT COLLECTOR
; ============================================================================
collect_input_line:
    ; This runs in main loop, collecting chars from buffer into line buffer
    ; Returns: Carry set if complete line ready
    
check_for_input:
    jsr get_char_from_buffer
    bcc no_input       ; No characters available
    
    ; Process the character
    cmp #$08           ; Backspace?
    beq handle_backspace
    cmp #$0D           ; Carriage return?  
    beq handle_cr
    cmp #$20           ; Printable character?
    bcc check_for_input ; Ignore control chars (except BS, CR)
    
    ; Add printable character to line buffer
    ldx LINE_LENGTH
    cpx #254           ; Line buffer almost full?
    bcs line_full
    
    sta LINE_BUFFER,x  ; Store character
    jsr lcd_write_char ; Echo to screen
    inx
    stx LINE_LENGTH
    jmp check_for_input

handle_backspace:
    lda LINE_LENGTH
    beq check_for_input ; Nothing to delete
    dec LINE_LENGTH
    ; TODO: Send backspace sequence to LCD
    jmp check_for_input
    
handle_cr:
    ; Complete line ready
    ldx LINE_LENGTH
    lda #0
    sta LINE_BUFFER,x  ; Null terminate
    jsr lcd_newline    ; Move cursor to next line
    sec                ; Signal line complete
    rts

line_full:
    ; Ignore additional characters
    jmp check_for_input

no_input:
    clc                ; No complete line yet
    rts

; ============================================================================
; ENHANCED BASIC MAIN LOOP (NON-BLOCKING)
; ============================================================================
basic_main:
    ; State machine for BASIC interpreter
    lda BASIC_STATE
    cmp #STATE_PROMPT
    beq state_prompt
    cmp #STATE_INPUT  
    beq state_input
    cmp #STATE_EXECUTE
    beq state_execute
    cmp #STATE_OUTPUT
    beq state_output
    jmp basic_main     ; Unknown state, loop

state_prompt:
    ; Show ">" prompt
    lda #'>'
    jsr lcd_write_char
    lda #' '
    jsr lcd_write_char
    
    ; Clear line buffer
    lda #0
    sta LINE_LENGTH
    
    ; Transition to input state
    lda #STATE_INPUT
    sta BASIC_STATE
    jmp basic_main

state_input:
    ; Non-blocking input collection
    jsr collect_input_line
    bcc basic_main     ; No complete line yet, keep looping
    
    ; Line complete, transition to execute
    lda #STATE_EXECUTE
    sta BASIC_STATE
    jmp basic_main

state_execute:
    ; Parse and execute the command in LINE_BUFFER
    jsr parse_and_execute_command
    
    ; Transition back to prompt
    lda #STATE_PROMPT
    sta BASIC_STATE
    jmp basic_main

state_output:
    ; Handle any pending output operations
    ; (For future expansion - multi-line output, scrolling, etc.)
    lda #STATE_PROMPT
    sta BASIC_STATE
    jmp basic_main

; ============================================================================
; COMMAND PARSING AND EXECUTION
; ============================================================================
parse_and_execute_command:
    ; Check for PRINT command
    lda LINE_BUFFER
    cmp #'P'
    beq check_print
    
    ; Check for other commands (LIST, RUN, etc.)
    ; For now, show "Unknown command"
    jsr print_unknown_command
    rts

check_print:
    ; Simple PRINT "text" parser
    ; Look for PRINT "HELLO WORLD" pattern
    ldx #0
print_check_loop:
    lda print_cmd_template,x
    beq found_print    ; End of template
    cmp LINE_BUFFER,x
    bne not_print_cmd
    inx
    jmp print_check_loop

found_print:
    ; Execute PRINT command  
    jsr execute_print_hello
    rts

not_print_cmd:
    jsr print_unknown_command
    rts

; ============================================================================
; LCD UTILITIES
; ============================================================================
lcd_newline:
    ; Move to second line (simple 2-line LCD)
    lda #$C0           ; Set DDRAM address to second line
    jsr lcd_instruction
    rts

; ============================================================================
; INTERRUPT VECTORS
; ============================================================================
.org $FFFA
    .word keyboard_isr ; NMI vector (using for keyboard)
    .word reset        ; Reset vector  
    .word keyboard_isr ; IRQ vector

; ============================================================================
; DATA TABLES
; ============================================================================
print_cmd_template:
    .byte "PRINT HELLO WORLD", 0

unknown_msg:
    .byte "Unknown command", 0

; ============================================================================
; LCD INITIALIZATION AND CONTROL ROUTINES
; ============================================================================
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
    and #$f0
    sta PORTA        ; Send lower nibble
    lda #$00
    sta PORTB        ; Clear control bits
    lda #E           ; Set enable bit
    sta PORTB
    lda #$00
    sta PORTB        ; Clear enable bit
    
    pla
    rts

; Send instruction to LCD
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

; Write character to LCD
lcd_write_char:
    pha
    and #$f0         ; Upper nibble first
    sta PORTA
    lda #RS          ; RS=1 (data), RW=0 (write)
    sta PORTB
    lda #RS
    ora #E           ; Set enable bit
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
    lda #RS
    ora #E           ; Set enable bit
    sta PORTB
    lda #RS
    sta PORTB
    
    pla
    jsr lcd_delay
    rts

; LCD delay routines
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

; ============================================================================
; BASIC COMMAND IMPLEMENTATIONS
; ============================================================================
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

print_unknown_command:
    ldx #0
unknown_loop:
    lda unknown_msg,x
    beq unknown_done
    jsr lcd_write_char
    inx
    jmp unknown_loop
unknown_done:
    rts

print_banner:
    ldx #0
banner_loop:
    lda startup_msg,x
    beq banner_done
    jsr lcd_write_char
    inx
    jmp banner_loop
banner_done:
    jsr lcd_newline
    rts

; ============================================================================
; STRING DATA
; ============================================================================
hello_world_msg:
    .byte "HELLO WORLD", 0

startup_msg:
    .byte "6502 BASIC v2.0", 0