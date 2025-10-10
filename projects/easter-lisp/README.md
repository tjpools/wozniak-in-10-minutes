# 🐰 Easter Date Calculator - Gauss's Algorithm in Lisp

A Common Lisp implementation of Carl Friedrich Gauss's famous algorithm for calculating Easter dates.

## 📖 About

This project implements Gauss's Easter algorithm, developed in 1800, which calculates the date of Easter Sunday for any given year in the Gregorian calendar (1583-4099) using pure mathematical computation without astronomical observations.

## 🤖 Why Common Lisp?

**Common Lisp** was chosen for this implementation because it exemplifies several key strengths that make it ideal for mathematical and algorithmic programming:

### 🧠 **Symbolic Computing Excellence**
- **S-expressions**: Lisp's syntax treats code as data, making mathematical expressions natural and readable
- **Interactive Development**: The REPL (Read-Eval-Print Loop) allows real-time algorithm testing and refinement
- **Symbolic Manipulation**: Perfect for mathematical algorithms where symbols and formulas are first-class citizens

### ⚡ **Language Strengths**
- **Homoiconicity**: Code is data, enabling powerful metaprogramming and mathematical expression
- **Functional Programming**: Pure functions and immutable data align perfectly with mathematical concepts
- **Dynamic Typing**: Eliminates type ceremony, focusing on algorithmic logic
- **Powerful Macros**: Can create domain-specific languages for mathematical notation
- **Garbage Collection**: Automatic memory management lets you focus on algorithms, not memory

### 🔬 **Mathematical Heritage**
- **Academic Roots**: Born in AI research at MIT (1958), designed for symbolic reasoning
- **Mathematical Tradition**: Used in computer algebra systems like Maxima and mathematical proofs
- **Recursive Elegance**: Natural expression of recursive mathematical definitions
- **Pattern Matching**: Built-in support for complex mathematical pattern recognition

### 🚀 **Practical Benefits**
- **Rapid Prototyping**: Test mathematical ideas quickly without boilerplate
- **Interactive Debugging**: Examine intermediate values during algorithm execution  
- **Cross-Platform**: Runs identically on Windows, macOS, Linux
- **Performance**: Modern implementations (SBCL) compile to efficient native code
- **Longevity**: 67+ years of development, proven stability and evolution

### 📐 **Perfect for Gauss's Algorithm**
```lisp
;; Mathematical clarity - the algorithm reads like the mathematical formula
(let* ((a (mod year 19))                    ; Year's position in 19-year cycle
       (h (mod (+ (* 19 a) b (- d) (- g) 15) 30))  ; Days to Paschal full moon
       (month (floor (+ h l (- (* 7 m)) 114) 31)))  ; Easter month
```

The mathematical nature of Gauss's algorithm—with its modular arithmetic, cyclic calculations, and symbolic relationships—maps beautifully onto Lisp's strengths in symbolic computation and functional programming.

## 🎯 Features

- **Accurate Easter calculation** using Gauss's original algorithm
- **Input validation** for supported year range (1583-4099)
- **Verification system** against known historical Easter dates
- **Interactive functions** for single year or range calculations
- **Educational explanations** of the algorithm's mathematical principles
- **Error handling** with informative messages

## 🚀 Usage

### Load the Program
```lisp
(load "easter.lisp")
(in-package :easter-calculator)
```

### Calculate Easter for Specific Year
```lisp
;; Calculate Easter for 2025
(easter-for-year 2025)
;; Output: 🐰 Easter 2025 falls on April 20

;; Get Easter date as data structure
(calculate-easter 2025)
;; Returns: (4 20)  ; April 20th

;; Test extreme cases
(easter-for-year 1818)  ; March 22 - earliest possible
(easter-for-year 2038)  ; April 25 - latest possible

;; Show extreme case analysis
(show-extreme-cases)
```

### Test Multiple Years
```lisp
;; Test Easter dates for 2024-2026
(test-easter-years 2024 2026)
```

### Verify Algorithm Accuracy
```lisp
;; Check against known Easter dates
(verify-algorithm)
```

### Run Complete Demo
```lisp
(main)
```

## 🧮 The Mathematics

Gauss's algorithm uses modular arithmetic to solve the complex problem of Easter dating:

1. **Metonic Cycle**: Uses the 19-year cycle where lunar phases repeat
2. **Century Corrections**: Accounts for leap year irregularities
3. **Solar/Lunar Adjustments**: Balances solar and lunar calendar differences
4. **Modular Arithmetic**: Employs remainders to cycle through calendar patterns

### Algorithm Steps:
- `a = year mod 19` (position in Metonic cycle)
- `b = year ÷ 100` (century number)
- Multiple correction factors for leap years and calendar drift
- Final calculation determines March or April date

## 📅 Historical Context

Easter's date determination has been a mathematical challenge since the Council of Nicaea (325 AD). Gauss's algorithm was revolutionary because it:

- Eliminated need for astronomical tables
- Provided purely computational solution
- Worked for any year in Gregorian calendar
- Required only basic arithmetic operations

## 🔍 Verification

The program includes verification against known Easter dates, including extreme cases:

**Extreme Cases:**
- 1818: March 22 (earliest possible Easter date)
- 2038: April 25 (latest possible Easter date)

**Recent Years:**
- 2020: April 12
- 2021: April 4
- 2022: April 17
- 2023: April 9
- 2024: March 31
- 2025: April 20

**Easter Date Range:** March 22 - April 25 (34 possible dates)

## 🛠 Requirements

- Common Lisp implementation (SBCL, CCL, CLISP, etc.)
- No external dependencies

## 📚 Educational Value

This project demonstrates:
- **Functional programming** patterns in Lisp
- **Mathematical algorithms** in code
- **Historical computation** methods
- **Calendar mathematics**
- **Modular arithmetic** applications
- **Language design philosophy** - how Lisp's design enhances mathematical expression

### 🔄 **Lisp vs Other Languages for Mathematical Programming**

**Why Lisp excels here:**
```lisp
;; Lisp: Mathematical expressions are clear and direct
(defun calculate-easter (year)
  (let* ((a (mod year 19))
         (b (floor year 100))
         (h (mod (+ (* 19 a) b (- d) (- g) 15) 30)))
    (list month day)))
```

**Compared to verbose alternatives:**
```java
// Java: Verbose syntax obscures mathematical meaning
public class EasterCalculator {
    public int[] calculateEaster(int year) {
        int a = year % 19;
        int b = year / 100;
        int h = (19 * a + b - d - g + 15) % 30;
        return new int[]{month, day};
    }
}
```

**Lisp advantages for mathematical work:**
- **Concise**: Less syntax noise, more mathematical clarity
- **Interactive**: Test formulas immediately in REPL
- **Flexible**: Easy to modify algorithms during development  
- **Symbolic**: Treats mathematical expressions as first-class data
- **Recursive**: Natural for mathematical induction and recursive definitions

## 🎓 Learning Extensions

Try modifying the code to:
- Add Julian calendar support (pre-1583)
- Calculate Orthodox Easter dates
- Implement other calendar algorithms
- Add graphical output or calendar display
- Extend to calculate other moveable feasts

## 🔗 References

- Carl Friedrich Gauss's original algorithm (1800)
- "Calendrical Calculations" by Reingold & Dershowitz
- Council of Nicaea Easter rules (325 AD)

---

*"Mathematics is the queen of sciences, and number theory is the queen of mathematics."* - Carl Friedrich Gauss