# Makefile for Ben Eater Breadboard Computer BIOS
# Builds both Assembly and C versions of the BIOS

# CC65 toolchain paths
CC65_HOME ?= ../cc65
CC = $(CC65_HOME)/bin/cl65
ASM = $(CC65_HOME)/bin/ca65
LINK = $(CC65_HOME)/bin/ld65

# Configuration for breadboard computer
CONFIG = breadboard.cfg

# Compiler flags
CFLAGS = -t none -C $(CONFIG) -O --cpu 65C02
AFLAGS = -g --cpu 65C02 
LDFLAGS = -C $(CONFIG)

# Source files
ASM_SOURCES = bios.s
C_SOURCES = bios.c
INTERRUPT_SOURCES = basic_interrupt_driven.s

# Output files
ASM_TARGET = bios_asm.bin
C_TARGET = bios_c.bin
HEX_ASM = bios_asm.hex
HEX_C = bios_c.hex

.PHONY: all clean asm c hex help ben basic symbols sim ghidra buffer_test buffer_disasm interrupt enhanced

# Default target - build both versions
all: asm c

# Build assembly version
asm: $(ASM_TARGET) $(HEX_ASM)

# Build C version  
c: $(C_TARGET) $(HEX_C)

# Build Ben Eater style a.out file
ben: bios.out bios_ben.bin

# Build BASIC version
basic: basic_bios.bin basic_bios.hex

# Create symbol analysis
symbols: basic_bios.bin
	@echo "Creating symbol analysis for BASIC BIOS..."
	../cc65/bin/od65 --dump-all basic_bios.o > basic_bios_symbols.txt
	../cc65/bin/da65 --start-addr 0x8000 basic_bios.bin > basic_bios_disassembly.txt
	@echo "Symbol analysis complete:"
	@echo "  basic_bios_symbols.txt     - Complete object file dump"
	@echo "  basic_bios_disassembly.txt - Full disassembly with addresses"

# Generate complete Ghidra analysis kit
ghidra: basic_bios.bin
	@echo "Generating Ghidra analysis kit..."
	@./generate_ghidra_kit.sh

# Run web-based simulator
sim: basic_simulator.html
	@echo "BASIC Simulator Ready!"
	@echo "===================="
	@echo ""
	@echo "Virtual Machine Options:"
	@echo "1. Open basic_simulator.html in web browser for interactive simulation"
	@echo "2. View EXECUTION_TRACE.md for complete instruction trace"
	@echo "3. See VIRTUAL_TESTING.md for online emulator options"
	@echo ""
	@echo "The simulator shows exactly what happens when you:"
	@echo "- Power on Ben Eater breadboard computer"
	@echo "- Boot from our 32KB BASIC ROM"
	@echo "- Execute PRINT HELLO WORLD commands"
	@echo ""
	@echo "Try: open basic_simulator.html in your browser!"

# Build simulator test version
sim_test.bin: sim_test.s
	@echo "Building simulator test version..."
	$(ASM) $(AFLAGS) -o sim_test.o sim_test.s
	$(LINK) -C none.cfg -o $@ sim_test.o

# Ben's approach: create a.out with full symbol information
bios.out: $(ASM_SOURCES) $(CONFIG)
	@echo "Building Ben Eater style a.out..."
	$(ASM) $(AFLAGS) -o bios.o $(ASM_SOURCES)
	$(LINK) $(LDFLAGS) -o $@ bios.o --mapfile bios.map
	@echo "a.out file: $@ (size: $$(stat -c%s $@) bytes)"

# Extract raw binary from a.out (what goes on EEPROM)
bios_ben.bin: bios.out
	@echo "Extracting raw binary for EEPROM..."
	@# For now, we'll copy our existing binary approach
	@# In a real setup, you'd use objcopy or similar to extract sections
	cp bios_asm.bin $@

# BASIC BIOS version
basic_bios.bin: basic_bios.s $(CONFIG)
	@echo "Building BASIC BIOS..."
	$(ASM) $(AFLAGS) -o basic_bios.o basic_bios.s
	$(LINK) $(LDFLAGS) -o $@ basic_bios.o
	@echo "BASIC BIOS: $@ (size: $$(stat -c%s $@) bytes)"

# Convert BASIC binary to hex
basic_bios.hex: basic_bios.bin
	@echo "Creating BASIC BIOS HEX file: $@"
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

# Interrupt-driven BASIC interpreter
interrupt: basic_interrupt.bin basic_interrupt.hex

# Enhanced BASIC interpreter with multiple commands
enhanced: basic_enhanced.bin basic_enhanced.hex

basic_enhanced.bin: basic_enhanced.s $(CONFIG)
	@echo "Building Enhanced BASIC interpreter..."
	$(ASM) $(AFLAGS) -o basic_enhanced.o basic_enhanced.s
	$(LINK) $(LDFLAGS) -o $@ basic_enhanced.o
	@echo "Enhanced BASIC: $@ (size: $$(stat -c%s $@) bytes)"

basic_enhanced.hex: basic_enhanced.bin
	@echo "Creating Enhanced BASIC HEX file: $@"
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

# Buffer test target
buffer_test: hello_buffer_test.bin hello_buffer_test.hex

hello_buffer_test.bin: hello_buffer_test.s $(CONFIG)
	@echo "Building Hello World Buffer Test..."
	$(ASM) $(AFLAGS) -o hello_buffer_test.o hello_buffer_test.s
	$(LINK) $(LDFLAGS) -o $@ hello_buffer_test.o
	@echo "Buffer Test: $@ (size: $$(stat -c%s $@) bytes)"

hello_buffer_test.hex: hello_buffer_test.bin
	@echo "Creating Buffer Test HEX file: $@"
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

# Buffer disassembly demo target
buffer_disasm: hello_buffer_disasm.bin hello_buffer_disasm.hex

hello_buffer_disasm.bin: hello_buffer_disasm.s $(CONFIG)
	@echo "Building Hello World Buffer Test with Disassembly..."
	$(ASM) $(AFLAGS) -o hello_buffer_disasm.o hello_buffer_disasm.s
	$(LINK) $(LDFLAGS) -o $@ hello_buffer_disasm.o
	@echo "Buffer Disasm: $@ (size: $$(stat -c%s $@) bytes)"

hello_buffer_disasm.hex: hello_buffer_disasm.bin
	@echo "Creating Buffer Disassembly HEX file: $@"
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

basic_interrupt.bin: basic_interrupt_simple.s $(CONFIG)
	@echo "Building Interrupt-Driven BASIC interpreter..."
	$(ASM) $(AFLAGS) -o basic_interrupt.o basic_interrupt_simple.s
	$(LINK) $(LDFLAGS) -o $@ basic_interrupt.o
	@echo "Interrupt BASIC: $@ (size: $$(stat -c%s $@) bytes)"

basic_interrupt.hex: basic_interrupt.bin
	@echo "Creating Interrupt BASIC HEX file: $@"
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

# Build hex files for EEPROM programming
hex: $(HEX_ASM) $(HEX_C)

# Assembly version
$(ASM_TARGET): $(ASM_SOURCES) $(CONFIG)
	@echo "Building Assembly BIOS..."
	$(ASM) $(AFLAGS) -o bios.o $(ASM_SOURCES)
	$(LINK) $(LDFLAGS) -o $@ bios.o
	@echo "Assembly BIOS: $@ (size: $$(stat -c%s $@) bytes)"

# C version
$(C_TARGET): $(C_SOURCES) $(CONFIG)
	@echo "Building C BIOS..."
	$(CC) $(CFLAGS) -o $@ $(C_SOURCES)
	@echo "C BIOS: $@ (size: $$(stat -c%s $@) bytes)"

# Convert binary to Intel HEX format for EEPROM programmers
%.hex: %.bin
	@echo "Creating HEX file: $@"
	@# Simple binary to hex conversion (you may need srec_cat or similar)
	@xxd -g 1 -u $< > $@.tmp && mv $@.tmp $@

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	rm -f *.o *.d *.bin *.hex *.tmp *.map

# Show help
help:
	@echo "Ben Eater Breadboard Computer BIOS Build System"
	@echo "=============================================="
	@echo ""
	@echo "Targets:"
	@echo "  all        - Build both Assembly and C versions"
	@echo "  asm        - Build Assembly version only"
	@echo "  c          - Build C version only"
	@echo "  basic      - Build BASIC interpreter version"
	@echo "  interrupt  - Build interrupt-driven BASIC interpreter"
	@echo "  enhanced   - Build enhanced multi-command BASIC interpreter"
	@echo "  buffer_test- Build Hello World circular buffer test"
	@echo "  buffer_disasm- Build buffer test with 6502 disassembly display"
	@echo "  ben        - Build Ben Eater style a.out"
	@echo "  hex        - Generate HEX files for EEPROM programming"
	@echo "  symbols    - Generate symbol analysis files"
	@echo "  sim        - Run web-based simulator"
	@echo "  ghidra     - Generate complete Ghidra analysis kit"
	@echo "  clean      - Remove build artifacts"
	@echo "  help       - Show this help"
	@echo ""
	@echo "Output files:"
	@echo "  bios_asm.bin     - Assembly BIOS binary"
	@echo "  bios_c.bin       - C BIOS binary"
	@echo "  basic_bios.bin   - BASIC interpreter BIOS"
	@echo "  bios.out         - Ben Eater style a.out"
	@echo "  *.hex            - HEX format for EEPROM programmers"
	@echo ""
	@echo "Usage:"
	@echo "  make           # Build both versions"
	@echo "  make asm       # Build assembly version"
	@echo "  make hex       # Create HEX files for EEPROM"
	@echo ""
	@echo "The binary files can be programmed to EEPROM starting at address $$8000"

# Show memory usage and other info
info: all
	@echo ""
	@echo "BIOS Build Information:"
	@echo "======================"
	@echo "Configuration: $(CONFIG)"
	@echo "Target ROM: $$8000-$$FFFF (32KB)"
	@echo ""
	@if [ -f $(ASM_TARGET) ]; then \
		echo "Assembly BIOS: $(ASM_TARGET) ($$(stat -c%s $(ASM_TARGET)) bytes)"; \
	fi
	@if [ -f $(C_TARGET) ]; then \
		echo "C BIOS: $(C_TARGET) ($$(stat -c%s $(C_TARGET)) bytes)"; \
	fi
	@echo ""
	@echo "To program EEPROM:"
	@echo "1. Use HEX files with your EEPROM programmer"  
	@echo "2. Program starting at ROM address $$8000"
	@echo "3. Ensure vectors at $$FFFA-$$FFFF are correct"