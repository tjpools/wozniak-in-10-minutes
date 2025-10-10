# PowerShell implementation mimicking Haskell's functional style
# This demonstrates Haskell concepts while running Gauss's Easter Algorithm

param(
    [int]$Year = 2025
)

# Haskell-style data type simulation
class EasterDate {
    [int]$month
    [int]$day
    
    EasterDate([int]$m, [int]$d) {
        $this.month = $m
        $this.day = $d
    }
    
    [string]ToString() {
        $monthName = if ($this.month -eq 3) { "March" } else { "April" }
        return "$monthName $($this.day)"
    }
}

# Pure function implementation (Haskell style)
function Calculate-Easter-Functional {
    param([int]$year)
    
    # Input validation (Haskell Either type simulation)
    if ($year -lt 1583 -or $year -gt 4099) {
        return @{ Success = $false; Error = "Year must be between 1583 and 4099" }
    }
    
    # Pure functional calculation - no mutable variables (Haskell let/where style)
    $a = $year % 19                           # Metonic cycle position
    $b = [Math]::Floor($year / 100)           # Century number
    $c = $year % 100                          # Year within century
    $d = [Math]::Floor($b / 4)                # Leap century calculation
    $e = $b % 4                               # Century leap remainder
    $f = [Math]::Floor(($b + 8) / 25)         # Moon's orbit correction
    $g = [Math]::Floor(($b - $f + 1) / 3)     # Sun's orbit correction
    $h = (19 * $a + $b - $d - $g + 15) % 30   # Paschal moon calculation
    $i = [Math]::Floor($c / 4)                # Century leap years
    $k = $c % 4                               # Century leap remainder
    $l = (32 + 2 * $e + 2 * $i - $h - $k) % 7  # Day of week correction
    $m = [Math]::Floor(($a + 11 * $h + 22 * $l) / 451)      # Calendar correction
    $easterMonth = [Math]::Floor(($h + $l - 7 * $m + 114) / 31)  # Final month
    $easterDay = (($h + $l - 7 * $m + 114) % 31) + 1            # Final day
    
    # Return success with EasterDate (Haskell Right constructor)
    return @{ 
        Success = $true
        Value = [EasterDate]::new($easterMonth, $easterDay)
    }
}

# Higher-order function simulation (Haskell map/filter style)
function Test-Easter-Range {
    param([int]$startYear, [int]$endYear)
    
    Write-Host "🐰 Easter Dates using Gauss's Algorithm (Functional Style)" -ForegroundColor Green
    Write-Host "=========================================================" -ForegroundColor Gray
    
    ($startYear..$endYear) | ForEach-Object {
        $result = Calculate-Easter-Functional -year $_
        if ($result.Success) {
            Write-Host "$_`: $($result.Value)" -ForegroundColor White
        } else {
            Write-Host "$_`: Error - $($result.Error)" -ForegroundColor Red
        }
    }
}

# Pattern matching simulation (Haskell case expressions)
function Show-Haskell-Concepts {
    Write-Host "🎓 Haskell Functional Programming Concepts Demonstrated" -ForegroundColor Yellow
    Write-Host "======================================================" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "🔹 Pure Functions:" -ForegroundColor Cyan
    Write-Host "   - No side effects: Calculate-Easter-Functional always returns same output for same input" -ForegroundColor White
    Write-Host "   - Referential transparency: Can replace function call with its result" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🔹 Algebraic Data Types:" -ForegroundColor Cyan
    Write-Host "   - EasterDate class simulates Haskell's: data EasterDate = EasterDate Int Int" -ForegroundColor White
    Write-Host "   - Type safety: month and day are guaranteed to be integers" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🔹 Maybe/Either Types (Error Handling):" -ForegroundColor Cyan
    Write-Host "   - Success/Error result simulates: Either String EasterDate" -ForegroundColor White
    Write-Host "   - No exceptions thrown, errors handled explicitly" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🔹 Higher-Order Functions:" -ForegroundColor Cyan
    Write-Host "   - ForEach-Object simulates Haskell's map function" -ForegroundColor White
    Write-Host "   - Functions as first-class values and parameters" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🔹 Immutability:" -ForegroundColor Cyan
    Write-Host "   - Variables never change after assignment (like Haskell)" -ForegroundColor White
    Write-Host "   - Eliminates entire classes of bugs related to mutable state" -ForegroundColor White
    Write-Host ""
}

function Show-Haskell-Vs-Imperative {
    Write-Host "⚡ Haskell vs Imperative Programming Comparison" -ForegroundColor Yellow
    Write-Host "===============================================" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "🟢 Haskell Advantages for Mathematical Programming:" -ForegroundColor Green
    Write-Host "   ✓ Type Safety: Catch errors at compile time, not runtime" -ForegroundColor White
    Write-Host "   ✓ Pure Functions: Mathematical clarity and correctness" -ForegroundColor White
    Write-Host "   ✓ Pattern Matching: Elegant handling of different cases" -ForegroundColor White
    Write-Host "   ✓ Lazy Evaluation: Infinite data structures and optimization" -ForegroundColor White
    Write-Host "   ✓ Composability: Build complex algorithms from simple parts" -ForegroundColor White
    Write-Host "   ✓ Academic Heritage: 37+ years of mathematical programming research" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🔵 Imperative Style Challenges:" -ForegroundColor Blue
    Write-Host "   ⚠ Mutable State: Variables can change, leading to bugs" -ForegroundColor White
    Write-Host "   ⚠ Side Effects: Functions can have hidden behaviors" -ForegroundColor White
    Write-Host "   ⚠ Runtime Errors: Type errors discovered during execution" -ForegroundColor White
    Write-Host "   ⚠ Complexity: Difficult to reason about large programs" -ForegroundColor White
    Write-Host ""
    
    Write-Host "🏛️ UK Universities using Haskell:" -ForegroundColor Magenta
    Write-Host "   • Cambridge University - Advanced Functional Programming" -ForegroundColor White
    Write-Host "   • Oxford University - Functional Programming courses" -ForegroundColor White
    Write-Host "   • Imperial College London - Computing with Haskell" -ForegroundColor White
    Write-Host "   • University of Edinburgh - Programming Language Theory" -ForegroundColor White
    Write-Host "   • University of Glasgow - Birthplace of Haskell (1987)" -ForegroundColor White
}

# Verification against known dates (Haskell list comprehension style)
function Verify-Haskell-Style {
    Write-Host "🔍 Algorithm Verification (Haskell Style)" -ForegroundColor Yellow
    Write-Host "=========================================" -ForegroundColor Gray
    
    # Test data (simulating Haskell list of tuples)
    $testData = @(
        @{Year = 1818; Expected = [EasterDate]::new(3, 22); Note = "Earliest possible Easter"}
        @{Year = 2020; Expected = [EasterDate]::new(4, 12); Note = "Recent year"}
        @{Year = 2021; Expected = [EasterDate]::new(4, 4);  Note = "Recent year"}
        @{Year = 2022; Expected = [EasterDate]::new(4, 17); Note = "Recent year"}
        @{Year = 2023; Expected = [EasterDate]::new(4, 9);  Note = "Recent year"}
        @{Year = 2024; Expected = [EasterDate]::new(3, 31); Note = "Recent year"}
        @{Year = 2025; Expected = [EasterDate]::new(4, 20); Note = "Current year"}
        @{Year = 2038; Expected = [EasterDate]::new(4, 25); Note = "Latest possible Easter"}
    )
    
    $correct = 0
    $total = $testData.Length
    
    # List comprehension style processing
    foreach ($testCase in $testData) {
        $result = Calculate-Easter-Functional -year $testCase.Year
        if ($result.Success) {
            $calculated = $result.Value
            $isCorrect = ($calculated.month -eq $testCase.Expected.month) -and ($calculated.day -eq $testCase.Expected.day)
            
            if ($isCorrect) { 
                $status = "✅ CORRECT"
                $correct++
            } else { 
                $status = "❌ WRONG" 
            }
            $noteText = if ($testCase.Note) { " - $($testCase.Note)" } else { "" }
            
            Write-Host "$($testCase.Year): $($calculated) ($status)$noteText" -ForegroundColor $(if ($isCorrect) { "Green" } else { "Red" })
        }
    }
    
    Write-Host ""
    Write-Host "Accuracy: $correct/$total ($([Math]::Round(100 * $correct / $total, 1))%)" -ForegroundColor Cyan
}

# Main function (Haskell IO monad style)
function Main {
    Write-Host "🐰 Gauss's Easter Algorithm - Haskell Style in PowerShell 🐰" -ForegroundColor Magenta
    Write-Host "=============================================================" -ForegroundColor Gray
    Write-Host ""
    
    # Calculate for current year
    $result = Calculate-Easter-Functional -year $Year
    if ($result.Success) {
        Write-Host "🐰 Easter $Year falls on $($result.Value)" -ForegroundColor Green
    } else {
        Write-Host "❌ $($result.Error)" -ForegroundColor Red
    }
    Write-Host ""
    
    # Test range
    Test-Easter-Range -startYear 2024 -endYear 2026
    Write-Host ""
    
    # Show Haskell concepts
    Show-Haskell-Concepts
    Write-Host ""
    
    # Show comparison
    Show-Haskell-Vs-Imperative
    Write-Host ""
    
    # Verify algorithm
    Verify-Haskell-Style
    Write-Host ""
    
    Write-Host "📚 Why Haskell for Mathematical Programming?" -ForegroundColor Yellow
    Write-Host "============================================" -ForegroundColor Gray
    Write-Host "Haskell's pure functional programming paradigm maps naturally" -ForegroundColor White
    Write-Host "to mathematical concepts, making algorithms like Gauss's Easter" -ForegroundColor White
    Write-Host "calculation both elegant and correct by construction." -ForegroundColor White
    Write-Host ""
    Write-Host "To run actual Haskell: Install GHC/GHCi and load EasterCalculator.hs" -ForegroundColor Cyan
    Write-Host "This demo shows Haskell concepts using PowerShell syntax." -ForegroundColor Cyan
}

# Run the main function
Main