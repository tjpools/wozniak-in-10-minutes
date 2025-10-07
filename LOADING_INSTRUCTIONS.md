# 📁 How to Load hello_buffer_test.bin in the Web Simulator

## 🎯 **Loading Methods:**

### **Method 1: Direct File Loading (Recommended)**
1. **Open Simulator**: `http://localhost:8081/basic_simulator.html`
2. **Look for "Load ROM" Button** or **"Choose File" Input**
3. **Click "Browse"** or **"Choose File"**
4. **Navigate to**: `/home/tjpools/OneLoneCoder/6502/breadboard_computer/`
5. **Select**: `hello_buffer_test.bin` 
6. **Click "Load"** or **"Upload"**

### **Method 2: Drag and Drop (If Supported)**
1. **Open File Manager**: Navigate to buffer test directory
2. **Locate**: `hello_buffer_test.bin` 
3. **Drag File**: From file manager to simulator browser window
4. **Drop**: On the simulator interface

### **Method 3: HEX File Loading (Alternative)**
1. **Use**: `hello_buffer_test.hex` instead of `.bin`
2. **Same Process**: Follow Method 1 but select the `.hex` file
3. **Advantage**: Text format, can view/edit if needed

## 🔧 **Simulator Interface Guide:**

### **Common UI Elements to Look For:**
- **"Load ROM"** button
- **"Choose File"** input field  
- **"Browse..."** button
- **File selector dialog**
- **"Upload ROM"** or **"Load Program"** button

### **File Path for Reference:**
```
Full Path: /home/tjpools/OneLoneCoder/6502/breadboard_computer/hello_buffer_test.bin
Size: 32,768 bytes (32KB)
Format: Binary ROM image
Load Address: $8000-$FFFF
```

## 🚀 **Step-by-Step Loading Process:**

### **Step 1: Verify Files**
```bash
cd ~/OneLoneCoder/6502/breadboard_computer
ls -la hello_buffer_test.*
```
**Expected Output:**
```
hello_buffer_test.bin (32768 bytes)
hello_buffer_test.hex (155648 bytes) 
hello_buffer_test.o   (5584 bytes)
hello_buffer_test.s   (6891 bytes)
```

### **Step 2: Open Simulator**
- **URL**: `http://localhost:8081/basic_simulator.html`
- **Check**: HTTP server running (`python3 -m http.server 8081`)

### **Step 3: Load Program**
1. **Click**: File loading interface in simulator
2. **Browse**: To the breadboard_computer directory
3. **Select**: `hello_buffer_test.bin` (32KB file)
4. **Confirm**: File loads successfully

### **Step 4: Initialize System**
1. **Click**: "Power On" or "Reset" button
2. **Watch**: LCD for "Buffer Test v1.0" banner
3. **Observe**: Automatic program execution

## 🎮 **Alternative: Manual ROM Loading**

### **If Simulator Doesn't Have File Loader:**
Some simulators require manual ROM setup:

1. **Copy HEX Content**: Open `hello_buffer_test.hex`
2. **Paste into Memory**: At address $8000
3. **Set PC**: Program Counter to $8000
4. **Reset**: System and run

### **Memory Layout:**
```
ROM Area: $8000-$FFFF (32KB)
Buffer:   $0200-$02FF (256 bytes)
Vectors:  $FFFA-$FFFF (Reset/IRQ)
```

## 🔍 **Verification Steps:**

### **After Loading:**
1. **Check File Size**: Should be exactly 32,768 bytes
2. **Verify Address**: ROM loaded at $8000-$FFFF
3. **Reset Vector**: Should point to $8000 (our reset routine)

### **During Execution:**
1. **LCD Output**: Clear, readable text
2. **Memory $0200**: Should show "HELLO WORLD" data
3. **Zero Page**: Pointers at $10, $11, $12

## ❗ **Troubleshooting:**

### **File Not Loading:**
- **Check File Path**: Ensure correct directory
- **File Permissions**: Verify file is readable  
- **File Size**: Must be exactly 32KB
- **Browser Cache**: Try hard refresh (Ctrl+F5)

### **Simulator Issues:**
- **Server Running**: Verify `http://localhost:8081` works
- **Console Errors**: Check browser developer tools
- **Alternative Port**: Try port 8080 if 8081 fails

### **ROM Format Issues:**
- **Try HEX**: Use `.hex` file if `.bin` fails
- **Manual Load**: Copy hex data to memory editor
- **Rebuild**: `make buffer_test` to regenerate files

## 🎯 **Quick Test:**

**Once loaded, you should see:**
```
Power On → "Buffer Test v1.0"
Auto-run → "Writing Buffer.."  
         → "Reading Buffer:"
         → "HELLO WORLD"
```

**Ready to load? The simulator is waiting for your buffer test program!** 🚀