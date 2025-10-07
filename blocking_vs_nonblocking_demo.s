; Demonstration: Blocking vs Non-Blocking Input Systems
; This shows why interrupt-driven circular buffers matter

; ============================================================================
; BLOCKING INPUT EXAMPLE (Current System)
; ============================================================================
blocking_input_demo:
    ; Traditional approach - system frozen during input
    
wait_for_input:
    ; Poll keyboard status register
    lda KEYBOARD_STATUS
    and #READY_BIT
    beq wait_for_input     ; ⚠️ SYSTEM COMPLETELY BLOCKED HERE
    
    ; Read the character
    lda KEYBOARD_DATA
    
    ; Process it
    jsr process_character
    
    ; Problem: Nothing else can happen while waiting!
    ; - No background tasks
    ; - No real-time updates  
    ; - No multi-tasking
    ; - Poor user experience
    
    rts

; ============================================================================
; NON-BLOCKING INPUT EXAMPLE (Interrupt System)  
; ============================================================================
nonblocking_input_demo:
    ; Modern approach - system responsive during input
    
check_for_input:
    jsr get_char_from_buffer  ; Check circular buffer
    bcc no_input_available    ; ✅ RETURN IMMEDIATELY if no data
    
    ; Process available character
    jsr process_character
    
    ; Check for more characters
    jmp check_for_input
    
no_input_available:
    ; ✅ SYSTEM REMAINS RESPONSIVE
    ; Can do other work:
    ; - Update displays
    ; - Run background tasks
    ; - Handle other events  
    ; - Maintain real-time performance
    
    rts

; ============================================================================
; MAIN LOOP COMPARISON
; ============================================================================

; BLOCKING SYSTEM - Poor responsiveness
blocking_main_loop:
    jsr wait_for_complete_line    ; ⚠️ Blocks here for seconds/minutes
    jsr execute_command
    jmp blocking_main_loop
    
; NON-BLOCKING SYSTEM - Excellent responsiveness  
nonblocking_main_loop:
    jsr collect_input_chars       ; ✅ Returns immediately  
    bcc no_complete_line         ; No complete line yet
    jsr execute_command          ; Execute when ready
no_complete_line:
    jsr update_display           ; ✅ Can update display
    jsr handle_timers           ; ✅ Can handle timing
    jsr check_other_events      ; ✅ Can process other events
    jmp nonblocking_main_loop

; ============================================================================
; REAL-WORLD IMPACT DEMONSTRATION
; ============================================================================

; Scenario: User typing "PRINT HELLO WORLD" while clock updates display

; BLOCKING SYSTEM TIMELINE:
; T=0.0s: User presses 'P'
; T=0.0s: System enters wait_for_complete_line
; T=1.0s: Clock should update → ❌ MISSED (system blocked)
; T=2.0s: Clock should update → ❌ MISSED (system blocked)  
; T=3.0s: Clock should update → ❌ MISSED (system blocked)
; T=5.7s: User presses ENTER
; T=5.7s: System processes "PRINT HELLO WORLD"
; T=5.8s: Display finally updates → User sees 3-second-old time!

; NON-BLOCKING SYSTEM TIMELINE:
; T=0.0s: User presses 'P' → ISR stores in buffer
; T=0.1s: Main loop processes 'P', echoes to screen
; T=1.0s: Clock updates → ✅ SMOOTH (main loop responsive)
; T=1.3s: User presses 'R' → ISR stores in buffer
; T=1.4s: Main loop processes 'R', echoes to screen  
; T=2.0s: Clock updates → ✅ SMOOTH (main loop responsive)
; T=5.7s: User presses ENTER → ISR stores in buffer
; T=5.7s: Main loop detects complete line
; T=5.7s: System processes "PRINT HELLO WORLD"
; Result: User always sees current time, responsive system!

; ============================================================================
; BUFFER OVERFLOW PROTECTION EXAMPLE
; ============================================================================

safe_buffer_store:
    ; Check buffer capacity before storing
    lda BUFFER_COUNT
    cmp #BUFFER_SIZE-1     ; Leave room for one more
    bcs buffer_full
    
    ; Store character safely
    ldx BUFFER_HEAD
    sta CIRCULAR_BUFFER,x
    inx                    ; Advance head
    stx BUFFER_HEAD
    inc BUFFER_COUNT
    rts

buffer_full:
    ; Handle overflow gracefully
    lda INPUT_FLAGS
    ora #FLAG_OVERFLOW
    sta INPUT_FLAGS
    ; Could also: beep, flash LED, log error
    rts

; ============================================================================
; INTERRUPT LATENCY COMPARISON
; ============================================================================

; Modern OS Interrupt Handling (for comparison):
; 1. Hardware interrupt signal
; 2. CPU saves context (many registers)  
; 3. OS interrupt dispatcher
; 4. Device driver handler
; 5. OS kernel processing
; 6. User space notification
; 7. Application processing
; Total: Microseconds to milliseconds

; 6502 Interrupt Handling (our system):
; 1. Hardware interrupt signal
; 2. CPU saves PC and status (automatic)
; 3. Jump to ISR (direct)
; 4. Save A,X,Y (3 instructions)
; 5. Process keystroke (5-10 instructions)
; 6. Restore A,X,Y (3 instructions)  
; 7. RTI (return from interrupt)
; Total: ~50 CPU cycles = 50 microseconds at 1MHz

; Result: 6502 system is often MORE responsive than modern systems!

keyboard_isr_optimized:
    ; Minimal ISR for maximum responsiveness
    pha                    ; 3 cycles - save A
    
    lda IFR               ; 4 cycles - check interrupt source
    and #%00000010        ; 2 cycles - test CA1
    beq not_keyboard      ; 2 cycles - branch if not keyboard
    
    lda PORTA             ; 4 cycles - read keyboard data
    ldx BUFFER_HEAD       ; 3 cycles - get buffer head
    sta CIRCULAR_BUFFER,x ; 5 cycles - store character
    inx                   ; 2 cycles - increment head
    stx BUFFER_HEAD       ; 3 cycles - store new head
    inc BUFFER_COUNT      ; 5 cycles - increment count
    
    lda PORTA             ; 4 cycles - clear interrupt (dummy read)
    
not_keyboard:
    pla                   ; 4 cycles - restore A
    rti                   ; 6 cycles - return from interrupt
    
    ; Total: ~41 cycles worst case = 41 microseconds
    ; This leaves 99.996% of CPU time for main program!