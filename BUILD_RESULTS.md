# Ben Eater 65C02 Breadboard Computer BIOS - Build Results

## Successfully Built BIOS Versions

### Assembly Version (bios_asm.bin)
- **Size**: 25 bytes (actual code)
- **ROM Size**: 32KB (filled with NOP instructions)
- **Features**: 
  - Uses 65C02 specific instructions (DEA - Decrement A)
  - LCD initialization and control routines
  - Hardware abstraction for VIA 6522
  - Interrupt vectors properly placed
  - Efficient assembly implementation

### C Version (bios_c.bin) 
- **Size**: 32KB (full ROM image)
- **Features**:
  - Higher-level C implementation
  - Same LCD and hardware functionality
  - Easier to modify and extend
  - Uses CC65 runtime for 65C02

## Key 65C02 Improvements Used

1. **DEA Instruction**: Decrement Accumulator directly (replaces SEC/SBC #1 sequence)
2. **Enhanced Addressing Modes**: Better code density
3. **Additional Instructions**: More efficient delay loops and bit manipulation

## Hardware Configuration

- **CPU**: 65C02 (CMOS version with additional instructions)
- **VIA**: 6522 at $6000-$600F
- **LCD**: 16x2 display in 4-bit mode
- **ROM**: $8000-$FFFF (32KB)
- **RAM**: $0000-$3FFF (16KB)
- **Reset Vector**: $FFFC-$FFFD
- **IRQ Vector**: $FFFE-$FFFF

## Programming Instructions

1. **For EEPROM Programming**:
   - Use bios_asm.hex or bios_c.hex files
   - Program to EEPROM starting at address $8000
   - Ensure AT28C256 or compatible 32KB EEPROM

2. **Hardware Connections**:
   - EEPROM A15-A0 to address bus
   - EEPROM D7-D0 to data bus
   - EEPROM /CE to address decoder output for $8000-$FFFF
   - EEPROM /OE to R/W (inverted)

## Next Steps

1. Program one of the BIOS versions to EEPROM
2. Install in breadboard computer
3. Connect LCD display according to Ben Eater's wiring
4. Power on and test LCD initialization
5. Extend BIOS with additional I/O routines as needed

## Build Commands

```bash
# Build assembly version
make asm

# Build C version  
make c

# Build both versions
make all

# Generate HEX files for EEPROM programming
make hex

# Show build information
make info

# Clean build artifacts
make clean
```

The BIOS is now ready for Ben Eater's 65C02 breadboard computer!