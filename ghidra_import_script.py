#!/usr/bin/env python3
"""
Ghidra Auto-Import Script for Ben Eater 65C02 BASIC Interpreter
Automatically imports symbols, memory regions, and annotations

Usage in Ghidra:
1. Import basic_bios.bin as Raw Binary
2. Set processor to 65C02, base address to 0x8000
3. Run this script via Script Manager
"""

# Memory layout definitions
ROM_BASE = 0x8000
ROM_SIZE = 0x8000
VIA_BASE = 0x6000

# Define memory regions
def setup_memory_blocks():
    """Create memory blocks for ROM and I/O regions"""
    
    # ROM block (if not already created during import)
    try:
        createMemoryBlock("ROM", toAddr(ROM_BASE), None, ROM_SIZE, False)
        print("Created ROM memory block")
    except:
        print("ROM block already exists")
    
    # VIA I/O block  
    try:
        createMemoryBlock("VIA_IO", toAddr(VIA_BASE), None, 0x10, False)
        setMemoryBlockSourceInfo(getMemoryBlock(toAddr(VIA_BASE)), "VIA 6522 I/O Registers")
        print("Created VIA I/O memory block")
    except:
        print("VIA I/O block creation failed or already exists")

# Symbol definitions
symbols = {
    # System entry points
    0x8000: ("reset_vector", "System boot/reset entry point"),
    0x8000: ("basic_start", "BASIC interpreter main entry"),
    0x8020: ("lcd_init", "LCD HD44780 initialization routine"),  
    0x8040: ("lcd_write_char", "LCD character output function"),
    0x8060: ("lcd_write_string", "LCD string output function"),
    0x8080: ("lcd_clear", "LCD clear display command"),
    0x80A0: ("lcd_home", "LCD cursor home command"),
    0x80C0: ("print_command", "BASIC PRINT command handler"),
    0x80E0: ("command_parser", "BASIC command parser"),
    0x8100: ("main_loop", "Main BASIC interpreter loop"),
    
    # Hardware interface
    0x8120: ("via_init", "VIA 6522 initialization"),
    0x8140: ("delay_ms", "Millisecond delay routine"),
    0x8160: ("delay_us", "Microsecond delay routine"),
    
    # String constants  
    0x8200: ("msg_banner", "System banner string"),
    0x8220: ("msg_prompt", "Command prompt string"),
    0x8240: ("msg_hello", "Hello World test string"),
    0x8260: ("msg_basic", "FROM BASIC! string"),
    
    # System variables
    0xF000: ("input_buffer", "Command input buffer (256 bytes)"),
    0xF100: ("string_buffer", "String processing buffer"),
    0xF200: ("cursor_pos", "LCD cursor position"),
    0xF201: ("display_line", "Current display line (0-1)"),
    0xF202: ("command_length", "Current command length"),
    
    # Hardware registers
    0x6000: ("VIA_PORTB", "VIA Port B Data Register"),
    0x6001: ("VIA_PORTA", "VIA Port A Data Register (LCD interface)"),
    0x6002: ("VIA_DDRB", "VIA Port B Data Direction"),
    0x6003: ("VIA_DDRA", "VIA Port A Data Direction"),
    0x600B: ("VIA_ACR", "VIA Auxiliary Control Register"),
    0x600C: ("VIA_PCR", "VIA Peripheral Control Register"),
    
    # Interrupt vectors
    0xFFFC: ("RESET_VECTOR", "Reset vector (points to 0x8000)"),
    0xFFFE: ("IRQ_VECTOR", "IRQ interrupt vector"),
    0xFFFA: ("NMI_VECTOR", "NMI interrupt vector"),
}

def create_symbols():
    """Create symbols with labels and comments"""
    for address, (name, description) in symbols.items():
        addr = toAddr(address)
        
        # Create symbol
        try:
            createLabel(addr, name, True)
            print(f"Created symbol: {name} at 0x{address:04X}")
        except:
            print(f"Symbol {name} already exists at 0x{address:04X}")
            
        # Add comment
        try:
            setPlateComment(addr, description)
            print(f"Added comment for {name}")
        except:
            print(f"Comment for {name} already exists")

# LCD control bit definitions
lcd_constants = {
    "LCD_E": 0x80,      # Enable bit (PA7)
    "LCD_RW": 0x40,     # Read/Write bit (PA6)
    "LCD_RS": 0x20,     # Register Select (PA5)
    "LCD_DATA_MASK": 0x0F  # Data bits (PA0-PA3)
}

def create_equates():
    """Create EQU-style constants"""
    for name, value in lcd_constants.items():
        try:
            # Create a symbol at the constant value
            addr = toAddr(value)
            createLabel(addr, name, False)
            setPlateComment(addr, f"LCD control constant: {name} = 0x{value:02X}")
            print(f"Created constant: {name} = 0x{value:02X}")
        except:
            print(f"Constant {name} already exists")

# Function signatures for analysis
function_sigs = [
    (0x8000, "basic_start", "void basic_start(void)"),
    (0x8020, "lcd_init", "void lcd_init(void)"),
    (0x8040, "lcd_write_char", "void lcd_write_char(char c)"),
    (0x8060, "lcd_write_string", "void lcd_write_string(char* str)"),
    (0x80C0, "print_command", "void print_command(char* args)"),
    (0x8100, "main_loop", "void main_loop(void)"),
    (0x8140, "delay_ms", "void delay_ms(unsigned int ms)"),
]

def create_functions():
    """Create function definitions with signatures"""
    for address, name, signature in function_sigs:
        addr = toAddr(address)
        
        try:
            # Create function
            createFunction(addr, name)
            print(f"Created function: {name} at 0x{address:04X}")
            
            # Add signature comment
            setPlateComment(addr, signature)
            print(f"Added signature: {signature}")
            
        except:
            print(f"Function {name} already exists or creation failed")

def setup_data_types():
    """Define custom data structures"""
    
    # Input buffer structure
    try:
        addr = toAddr(0xF000)
        createData(addr, ByteDataType())  # length
        createLabel(addr, "input_buffer_length", False)
        
        addr = toAddr(0xF001) 
        createData(addr, ByteDataType())  # cursor
        createLabel(addr, "input_buffer_cursor", False)
        
        addr = toAddr(0xF002)
        createData(addr, ArrayDataType(CharDataType(), 254, 1))  # data array
        createLabel(addr, "input_buffer_data", False)
        
        print("Created input buffer structure")
    except:
        print("Input buffer structure creation failed")

def add_analysis_bookmarks():
    """Add bookmarks for key analysis points"""
    
    bookmarks = [
        (0x8000, "SYSTEM_START", "System initialization begins here"),
        (0x8100, "MAIN_LOOP", "Main BASIC interpreter loop"),
        (0x80C0, "PRINT_CMD", "PRINT command implementation"), 
        (0x8040, "LCD_OUTPUT", "LCD character output routine"),
        (0xFFFC, "RESET_VEC", "Reset vector - system entry point"),
    ]
    
    for address, category, description in bookmarks:
        try:
            createBookmark(toAddr(address), category, description)
            print(f"Created bookmark: {category} at 0x{address:04X}")
        except:
            print(f"Bookmark {category} already exists")

def main():
    """Main script execution"""
    print("Setting up Ben Eater 65C02 BASIC Interpreter analysis...")
    print("=" * 60)
    
    # Setup memory layout
    print("\n1. Setting up memory blocks...")
    setup_memory_blocks()
    
    # Create symbols
    print("\n2. Creating symbols...")  
    create_symbols()
    
    # Create constants
    print("\n3. Creating constants...")
    create_equates()
    
    # Create functions
    print("\n4. Creating functions...")
    create_functions()
    
    # Setup data structures
    print("\n5. Setting up data types...")
    setup_data_types()
    
    # Add bookmarks
    print("\n6. Adding analysis bookmarks...")
    add_analysis_bookmarks()
    
    print("\n" + "=" * 60)
    print("Ghidra setup complete!")
    print("Key areas to analyze:")
    print("- 0x8000: System startup and initialization")
    print("- 0x8100: Main interpreter loop")
    print("- 0x80C0: PRINT command implementation")
    print("- 0x8200+: String constants and data")
    print("- 0xF000+: System variables and buffers")
    print("\nRecommended next steps:")
    print("1. Run auto-analysis (Analysis -> Auto Analyze)")  
    print("2. Review function call graph")
    print("3. Examine string references")
    print("4. Trace execution flow from reset vector")

if __name__ == "__main__":
    main()