# VS Code Workflow Guide for 6502 BASIC Interpreter

## 🚀 **Getting Started**

### 1. Open the Workspace
```bash
code basic-interpreter.code-workspace
```

### 2. Install Recommended Extensions
VS Code will prompt you to install recommended extensions:
- **Hex Editor** - View binary files
- **Assembly Language Support** - Syntax highlighting for .s files  
- **Markdown All in One** - Enhanced markdown editing
- **Makefile Tools** - Build system integration
- **Code Runner** - Quick command execution

---

## 🔧 **Key VS Code Features for Your Project**

### **Task Runner (Ctrl+Shift+P → Tasks)**
- **🔧 Build BASIC Interpreter** - Compile `basic_bios.s` → `basic_bios.bin`
- **🎮 Start Virtual Machine Simulator** - Launch web-based 6502 simulator  
- **🔍 Generate Ghidra Analysis Kit** - Create symbol tables and analysis files
- **📊 Analyze Binary (Hex Dump)** - Quick binary inspection
- **🗂️ View Symbol Table** - Show function addresses and names
- **🧹 Clean Build Artifacts** - Remove temporary files
- **📋 Show Project Info** - Display build targets and file sizes

### **File Associations**
- **`.s` files** → Assembly syntax highlighting
- **`.bin` files** → Open with Hex Editor  
- **`.hex` files** → Intel hex format viewer
- **`.cfg` files** → Linker configuration (INI syntax)
- **`.sym` files** → Symbol tables (plain text)

### **Code Snippets for 6502 Assembly**
Type these prefixes and press Tab:
- **`sub`** → Complete subroutine template
- **`lcd_char`** → LCD character output code
- **`lcd_string`** → String display loop  
- **`via`** → VIA 6522 register access
- **`memclear`** → Memory clearing loop
- **`basic_cmd`** → BASIC command handler template

---

## 📂 **Project Navigation**

### **Explorer Panel Organization**
Files are organized by type:
```
📁 6502 BASIC Interpreter/
├── 📄 Assembly Source
│   ├── basic_bios.s          # Main BASIC interpreter
│   ├── bios.s               # Original Ben Eater BIOS  
│   └── sim_test.s           # Virtual machine test
├── ⚙️ Build System
│   ├── Makefile             # Build automation
│   ├── breadboard.cfg       # Linker configuration
│   └── .vscode/             # VS Code workspace settings
├── 🔧 Binary Artifacts  
│   ├── basic_bios.bin       # ROM image (32KB)
│   ├── basic_bios.hex       # Intel hex format
│   └── *.o                  # Object files
├── 🔍 Analysis & Debugging
│   ├── ghidra_symbols.sym   # Symbol table for Ghidra
│   ├── ghidra_metadata.txt  # Comprehensive documentation
│   ├── analysis_report.md   # Ghidra setup guide
│   └── basic_bios_disasm.s  # Disassembly output
├── 🌐 Virtual Testing
│   ├── basic_simulator.html # Web-based 6502 emulator
│   └── index.html           # Project landing page
└── 📚 Documentation
    ├── README.md            # Project overview
    ├── EPILOGUE.md          # Philosophical reflections
    ├── GHIDRA_ANALYSIS_GUIDE.md
    └── *.md                 # Comprehensive docs
```

---

## 🎯 **Typical Workflow**

### **1. Edit Assembly Code**
- Open `basic_bios.s` in the main editor
- Use assembly syntax highlighting
- Insert code with 6502 snippets (type `sub` + Tab)
- Comments automatically highlighted in green

### **2. Build & Test**  
- **Ctrl+Shift+P** → "Tasks: Run Task"
- Select **🔧 Build BASIC Interpreter**
- Check terminal output for errors
- Run **🎮 Start Virtual Machine Simulator** to test

### **3. Binary Analysis**
- **Right-click** `basic_bios.bin` → "Open With → Hex Editor"
- View raw bytes, search for patterns
- Use **📊 Analyze Binary (Hex Dump)** task for quick inspection

### **4. Ghidra Integration**
- Run **🔍 Generate Ghidra Analysis Kit** task
- Import `basic_bios.bin` in Ghidra as Raw Binary (base 0x8000)
- Use File → Import → Symbol Table → select `ghidra_symbols.sym`
- Cross-reference between VS Code source and Ghidra analysis

### **5. Documentation**
- **Ctrl+Shift+V** to preview markdown files
- Edit documentation with live preview
- All `.md` files have enhanced markdown support

---

## 🔍 **Advanced Features**

### **Integrated Terminal**
- **Ctrl+`** to open terminal
- Automatically opens in project directory
- Run make commands directly: `make basic`, `make sim`, `make clean`

### **Search & Replace**
- **Ctrl+Shift+F** for project-wide search
- Exclude binary files automatically (configured in settings)
- Search assembly mnemonics across all source files

### **Problems Panel**
- Build errors appear in Problems panel  
- Click errors to jump to source line
- Integrated with CC65 assembler output

### **Source Control** 
- Git integration built-in
- View file changes, commit history
- Compare versions side-by-side

---

## 🛠️ **Customization**

### **Settings.json Features**
- Assembly file associations
- Custom syntax highlighting for 6502 mnemonics  
- Rulers at 80/120 columns for assembly formatting
- Tab size optimized for assembly code
- Terminal defaults to bash in project directory

### **Keyboard Shortcuts**
- **F5** → Run build task
- **Ctrl+Shift+P** → Command palette (access all tasks)
- **Ctrl+`** → Toggle terminal
- **Ctrl+Shift+V** → Preview markdown
- **Ctrl+K Ctrl+O** → Open folder/workspace

---

## 🎮 **Virtual Machine Integration**

### **Web-Based Testing**
1. Run **🎮 Start Virtual Machine Simulator** task
2. VS Code opens `basic_simulator.html` in Simple Browser
3. Load `basic_bios.bin` in the simulator  
4. Step through code execution
5. Test BASIC commands interactively

### **Debugging Workflow**
1. Edit assembly code in VS Code
2. Build with **🔧 Build BASIC Interpreter** 
3. Test in virtual machine simulator
4. Analyze with hex editor if needed
5. Import to Ghidra for detailed reverse engineering

---

## 📊 **Project Statistics**

Use the **📋 Show Project Info** task to see:
- Source code line counts
- Binary file sizes  
- Build target status
- Documentation coverage
- Symbol table completeness

This gives you a complete overview of your project health and progress.

---

*VS Code transforms your 6502 BASIC interpreter into a professional development environment with modern tooling while preserving the retro computing authenticity!* 🚀✨