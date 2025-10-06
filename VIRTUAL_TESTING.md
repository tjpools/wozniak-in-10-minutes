# 6502 Virtual Machine Testing

Since we need a proper 6502 emulator format, let's create multiple approaches to test our BASIC interpreter.

## Option 1: Online 6502 Emulators

### Easy6502 (Browser-based)
Website: https://skilldrick.github.io/easy6502/

Our code converted for Easy6502:

```assembly
; HELLO WORLD for Easy6502 simulator
LDA #$48  ; 'H'
STA $0200
LDA #$45  ; 'E' 
STA $0201
LDA #$4c  ; 'L'
STA $0202
STA $0203
LDA #$4f  ; 'O'
STA $0204
LDA #$20  ; Space
STA $0205
LDA #$57  ; 'W'
STA $0206
LDA #$4f  ; 'O'
STA $0207
LDA #$52  ; 'R'
STA $0208
LDA #$4c  ; 'L'
STA $0209
LDA #$44  ; 'D'
STA $020a
```

## Option 2: VICE Emulator (C64 mode)
If VICE is available, we can run our code in C64 mode.

## Option 3: 6502 Debugger/Monitor

Let's create a step-by-step trace of what our BASIC interpreter does:

### Execution Trace:
1. **$8000**: `LDX #$FF` - Initialize stack
2. **$8002**: `TXS` - Set stack pointer
3. **$8003**: `CLI` - Enable interrupts
4. **$8004**: Load startup message
5. **$801F**: Jump to BASIC interpreter
6. **$811D**: Main BASIC loop
7. **$8148**: Execute PRINT "HELLO WORLD"
8. **$8159**: Execute PRINT "FROM BASIC!"

### Memory State During Execution:
- **Stack**: $01FF (top of page 1)
- **String Area**: $81BC = "HELLO WORLD"
- **Display Buffer**: Characters sent to LCD at $6000-$600F

## Option 4: Create Our Own Simple Tracer

Let's build a simple instruction tracer that shows what our code does.