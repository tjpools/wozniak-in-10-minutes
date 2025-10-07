# BASIC Test Programs for 6502 Interpreter

## Test Program 1: Simple Commands (Enhanced BASIC)

Our enhanced BASIC interpreter supports these commands by pressing the button repeatedly:

1. **PRINT HELLO** - Should display "HELLO!" on LCD
2. **PRINT WORLD** - Should display "WORLD!" on LCD  
3. **PRINT BASIC** - Should display "BASIC RULES!" on LCD
4. **PRINT 6502** - Should display "6502 FOREVER!" on LCD
5. **HELP** - Should display "CMDS: PRINT HELP" on LCD

## Test Program 2: Interrupt-Driven Input (Interrupt BASIC)

The interrupt-driven BASIC uses a circular buffer for real-time input:

1. **Power on** - Should show "6502 BASIC v2.0" banner
2. **Type commands** - Each keypress should be immediately buffered
3. **Press ENTER** - Should process the complete command
4. **Response time** - Should be ~47μs interrupt latency

## Test Program 3: Performance Comparison

Compare the three interpreters:

### Synchronous BASIC (basic_bios.bin):
- Input blocking: Main loop waits for complete input
- Response time: Seconds (human typing speed)
- CPU utilization: 100% during input wait

### Interrupt-Driven BASIC (basic_interrupt.bin):
- Input non-blocking: ISR handles keypresses in background  
- Response time: 47μs interrupt latency
- CPU utilization: 99.976% available during input

### Enhanced BASIC (basic_enhanced.bin):
- Command cycling: Button press cycles through 5 commands
- Immediate response: No input wait needed
- Educational value: Shows command dispatch patterns

## Testing Procedure

### 1. Load Enhanced BASIC (basic_enhanced.bin)
```
Power On → Shows "6502 BASIC v3.0"
Press Button → Cycles through: PRINT HELLO → PRINT WORLD → PRINT BASIC → PRINT 6502 → HELP
Each command executes immediately and shows result on LCD
```

### 2. Load Interrupt-Driven BASIC (basic_interrupt.bin)  
```
Power On → Shows "6502 BASIC v2.0"
Type: PRINT "HELLO"
Press Enter → Should display "HELLO" on LCD
Type: HELP
Press Enter → Should display command help
```

### 3. Compare Responsiveness
- Enhanced: Immediate response (button press)
- Interrupt: Near-immediate (47μs latency) 
- Synchronous: Delayed (blocking input)

## Expected Behaviors

### Enhanced BASIC Success Criteria:
✅ Power-on banner displays correctly
✅ Button cycles through all 5 commands in sequence
✅ Each PRINT command displays correct message
✅ HELP command shows available commands
✅ LCD updates smoothly without corruption

### Interrupt BASIC Success Criteria:
✅ Interrupt vectors configured correctly ($FFFA-$FFFF)
✅ Circular buffer accepts input without loss
✅ ISR completes in ~47 CPU cycles (47μs at 1MHz)
✅ Main loop remains responsive during input
✅ Command parsing works correctly

### Common Issues to Watch:
❌ LCD corruption (timing issues)
❌ Lost keypresses (buffer overflow)
❌ Frozen system (interrupt vector errors)
❌ Incorrect command parsing
❌ Memory conflicts ($0200 buffer vs other data)

## Technical Details

### Memory Layout:
- ROM: $8000-$FFFF (32KB)
- Circular Buffer: $0200-$02FF (256 bytes)
- Zero Page: $00-$FF (pointers, variables)
- VIA 6522: $6000-$600F
- LCD: $6000-$6001 (via VIA)

### Interrupt Configuration:
```
VIA PCR: %00000001 (CA1 positive edge)
VIA IER: %10000010 (Enable CA1 interrupt)
Vector: $FFFA (NMI), $FFFC (Reset), $FFFE (IRQ)
```

This comprehensive test suite validates both the educational concepts and practical implementation of interrupt-driven computing on the 6502 breadboard computer.