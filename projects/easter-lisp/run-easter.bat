@echo off
echo 🐰 Gauss's Easter Algorithm - Lisp Implementation
echo ============================================
echo.
echo This program calculates Easter dates using Carl Friedrich Gauss's
echo mathematical algorithm from 1800.
echo.
echo Requirements: Common Lisp (SBCL, CLISP, CCL, etc.)
echo.
echo To run with SBCL:
echo   sbcl --load easter.lisp --eval "(easter-calculator:main)" --quit
echo.
echo To run with CLISP:
echo   clisp -i easter.lisp -x "(easter-calculator:main)"
echo.
echo Interactive mode:
echo   1. Start your Lisp REPL
echo   2. (load "easter.lisp")
echo   3. (in-package :easter-calculator)
echo   4. (main)
echo.
echo Available functions:
echo   - (easter-for-year 2025)      ; Calculate specific year
echo   - (test-easter-years 2020 2030) ; Test range
echo   - (verify-algorithm)          ; Check accuracy
echo   - (explain-algorithm)         ; Show explanation
echo.
pause