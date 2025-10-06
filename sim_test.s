; Simple BASIC Simulator Test
; A minimal version for testing in sim65

.pc02                ; Enable 65C02 instruction set

; Memory map for simulator
.org $8000

reset:
    ; Initialize system
    ldx #$ff
    txs
    cli
    
    ; Simple "Hello World" output to console
    ; In sim65, we can output to stdout using specific addresses
    
    ; Print our message
    ldx #0
print_loop:
    lda message,x
    beq done
    ; Output character (sim65 console output)
    sta $f001         ; sim65 console output address
    inx
    jmp print_loop
    
done:
    ; End simulation
    brk               ; Break instruction to stop sim65

message:
    .byte "HELLO WORLD FROM 65C02 BASIC!", $0A, 0

; Interrupt vectors
.org $FFFA
    .word $8000       ; NMI
    .word reset       ; Reset  
    .word $8000       ; IRQ