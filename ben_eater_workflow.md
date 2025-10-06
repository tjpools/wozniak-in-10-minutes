# Ben Eater's Typical BIOS Build Workflow

## Ben's Approach:

```bash
# 1. Assemble to a.out format (with symbols and debug info)
ca65 -g --cpu 65C02 bios.s -o bios.o

# 2. Link to create executable a.out file  
ld65 -C breadboard.cfg bios.o -o bios.out

# 3. Extract raw binary from a.out for EEPROM programming
# (This step removes ELF headers, symbols, etc. - just raw code/data)
```

## What Each Step Contains:

### bios.o (Object File)
- **Object Layout**: Functions, data, unresolved symbols
- Contains: Code sections, symbol table, relocation info
- **No addresses yet** - everything is relative

### bios.out (a.out/ELF Executable) 
- **Address Layout**: Everything placed at final addresses
- Contains: Resolved addresses, symbol table, debug info, section headers
- **Full executable** with metadata

### bios.bin (Raw Binary)
- **Pure ROM Image**: Just the bytes that go on the EEPROM
- Contains: Only code and data, no metadata
- **What the CPU sees** when it reads from ROM

## Ben's Configuration Strategy:

Ben often puts his memory layout and vectors directly in the assembly code or uses a simple linker script, then extracts just the ROM portion he needs for the EEPROM.

The a.out file lets him:
- Keep all the symbol information for debugging
- Use tools that understand executable formats
- Extract different sections to different ROM chips if needed
- Analyze the build with standard Unix tools (objdump, nm, etc.)