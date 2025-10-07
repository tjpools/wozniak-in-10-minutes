# Interrupt-Driven BASIC Interpreter Design

## 🎯 **Why Interrupt-Driven Input?**

### **Current Limitation:**
Our existing BASIC interpreter is **synchronous** - it blocks waiting for complete input before doing anything else. Real computers need **asynchronous, non-blocking** input systems.

### **Real-World Requirements:**
- **Background input collection** while BASIC programs run
- **Immediate response** to user keystrokes  
- **Multi-tasking capability** (input + execution + output)
- **Proper line editing** (backspace, cursor movement)
- **Buffer overflow protection**

---

## 🔧 **Circular Buffer Architecture**

### **Memory Layout:**
```
$0200-$02FF: CIRCULAR_BUFFER (256 bytes)
$0080: BUFFER_HEAD     ; Write pointer (0-255)
$0081: BUFFER_TAIL     ; Read pointer (0-255)  
$0082: BUFFER_COUNT    ; Current buffer usage
$0083: INPUT_FLAGS     ; System state flags
```

### **Circular Buffer Operation:**
```
Empty Buffer:     HEAD=0, TAIL=0, COUNT=0
Add 'A':         HEAD=1, TAIL=0, COUNT=1, [0]='A'
Add 'B':         HEAD=2, TAIL=0, COUNT=2, [0]='A',[1]='B'
Read char:       HEAD=2, TAIL=1, COUNT=1, return 'A'
Wrap around:     HEAD wraps at 256 → 0
```

### **Buffer Full Handling:**
- **Prevent overflow:** Reject new input when COUNT ≥ 255
- **Set overflow flag:** Alert user that input was lost
- **Ring buffer behavior:** Optional overwrite oldest data

---

## ⚡ **Interrupt Service Routine (ISR)**

### **Hardware Setup:**
```assembly
; VIA 6522 Configuration for Keyboard
PCR = $600C    ; Peripheral Control Register
IER = $600E    ; Interrupt Enable Register
IFR = $600D    ; Interrupt Flag Register

; Configure CA1 for keyboard ready signal
lda #%00000001 ; CA1 positive edge
sta PCR
lda #%10000010 ; Enable CA1 interrupt  
sta IER
```

### **ISR Flow:**
1. **Save registers** (A, X, Y, flags)
2. **Check interrupt source** (CA1 keyboard ready?)
3. **Read keyboard data** from Port A
4. **Store in circular buffer** if space available
5. **Set flags** for special characters (CR, ESC, etc.)
6. **Clear interrupt** by reading Port A
7. **Restore registers** and return

### **ISR Timing Constraints:**
- **Keep ISR short** - Minimize interrupt latency
- **No LCD operations** in ISR (too slow)
- **No complex processing** in ISR
- **Just collect and buffer** raw keystrokes

---

## 🎮 **Non-Blocking Main Loop**

### **State Machine Architecture:**
```
STATE_PROMPT  → Show ">" prompt → STATE_INPUT
STATE_INPUT   → Collect keystrokes → STATE_EXECUTE (on CR)
STATE_EXECUTE → Parse/run command → STATE_PROMPT  
STATE_OUTPUT  → Handle multi-line output → STATE_PROMPT
```

### **Non-Blocking Input Collection:**
```assembly
collect_input_line:
    jsr get_char_from_buffer  ; Check for available input
    bcc no_input              ; None available, return immediately
    
    ; Process character (echo, add to line, handle special keys)
    ; Return carry=1 if complete line ready
    
no_input:
    clc                       ; No complete line yet
    rts                       ; Return immediately (non-blocking!)
```

### **Main Loop Benefits:**
- **Responsive system** - Never blocks for input
- **Background processing** possible during input
- **Immediate feedback** on keystrokes
- **Proper line editing** with backspace/delete

---

## ⌨️ **Advanced Input Features**

### **Line Editing Capabilities:**
- **Backspace:** Remove last character, update display
- **Delete:** Remove character at cursor position  
- **Cursor movement:** Left/right arrows (future)
- **Line history:** Up/down arrows for previous commands
- **Tab completion:** Complete BASIC keywords

### **Special Key Handling:**
```assembly
; Character Classification in ISR
CR ($0D):     Set FLAG_CR_PENDING → End of line
ESC ($1B):    Set FLAG_ESC_PENDING → Escape sequences  
BS ($08):     Set FLAG_BS_PENDING → Backspace
TAB ($09):    Set FLAG_TAB_PENDING → Tab completion
Ctrl+C:       Set FLAG_BREAK_PENDING → Break execution
```

### **Escape Sequence Processing:**
- **Arrow keys:** `ESC [ A/B/C/D` for cursor movement
- **Function keys:** `ESC [ nn ~` for shortcuts  
- **Alt combinations:** Extended command shortcuts

---

## 🚀 **BASIC Interpreter Enhancements**

### **Concurrent Operations:**
```assembly
basic_main:
    ; Check for user input (non-blocking)
    jsr handle_input_events
    
    ; Continue BASIC program execution  
    jsr continue_basic_execution
    
    ; Update display/output
    jsr handle_output_events
    
    ; Check for break conditions
    jsr check_break_conditions
    
    jmp basic_main
```

### **Multi-Line Program Support:**
- **Line numbers:** `10 PRINT "HELLO"`
- **Program storage:** Store lines in memory
- **LIST command:** Display program
- **RUN command:** Execute from first line
- **GOTO/GOSUB:** Flow control

### **Variable Management:**
- **String variables:** A$, B$, NAME$
- **Numeric variables:** A, B, X, Y
- **Array support:** DIM A(100)
- **Zero page optimization** for frequently used vars

---

## 🔧 **Implementation Strategy**

### **Phase 1: Basic Circular Buffer**
- ✅ Interrupt-driven keyboard input
- ✅ Circular buffer storage  
- ✅ Non-blocking character retrieval
- ✅ Simple echo to LCD

### **Phase 2: Line Editing**
- 🔄 Backspace/delete handling
- 🔄 Line buffer management
- 🔄 Cursor position tracking
- 🔄 Visual feedback

### **Phase 3: Enhanced BASIC**
- 🔲 Line numbers and program storage
- 🔲 Multiple commands (LIST, RUN, SAVE)
- 🔲 Variables and expressions
- 🔲 Control structures (IF/THEN, FOR/NEXT)

### **Phase 4: Advanced Features**
- 🔲 Command history
- 🔲 Tab completion  
- 🔲 Multi-line editing
- 🔲 Syntax highlighting (if possible on LCD)

---

## ⚡ **Performance Considerations**

### **Interrupt Latency:**
- **ISR duration:** < 50 microseconds target
- **Register save/restore:** ~20 cycles
- **Buffer operations:** ~30 cycles  
- **Interrupt acknowledgment:** ~10 cycles

### **Buffer Sizing:**
- **256 bytes:** Good balance of memory usage vs capacity
- **Typing speed:** ~5 chars/second average, burst to 20 chars/second
- **Buffer lifetime:** 256 chars ÷ 20 chars/sec = 12+ seconds buffer

### **Memory Usage:**
```
Circular Buffer:    256 bytes ($0200-$02FF)
Buffer Pointers:    4 bytes (zero page)
Line Buffer:        256 bytes ($0300-$03FF)  
State Variables:    16 bytes (zero page)
Total:             ~532 bytes
```

---

## 🎯 **Hardware Integration**

### **Ben Eater Breadboard Compatibility:**
- **VIA 6522 interrupts:** CA1 line for keyboard ready
- **LCD timing:** Non-blocking LCD updates in main loop
- **Clock speed:** 1MHz 65C02 provides adequate interrupt response
- **Memory layout:** Fits within available RAM space

### **Future Expansion:**
- **CA2 interrupt:** Second input device (mouse, joystick)
- **Timer interrupts:** Real-time clock, sound generation
- **CB1/CB2:** Serial communication, printer port
- **Multiple VIAs:** Extended I/O capabilities

---

## 💡 **Why This Matters**

### **Educational Value:**
- **Interrupt programming:** Fundamental OS concept
- **Real-time systems:** Response time constraints  
- **Concurrent processing:** Multi-tasking basics
- **Hardware/software interface:** Direct register manipulation

### **Historical Accuracy:**
- **Apple II keyboard:** Used similar interrupt-driven input
- **Commodore 64:** Interrupt-based I/O management
- **Early personal computers:** All used these techniques

### **Modern Relevance:**
- **Embedded systems:** Still use interrupt-driven I/O
- **Device drivers:** Same concepts in Linux/Windows
- **Real-time applications:** Interrupt latency still critical

---

This interrupt-driven system transforms your BASIC interpreter from a simple demo into a **real interactive computing system** - just like the personal computers that launched the revolution! 🚀✨