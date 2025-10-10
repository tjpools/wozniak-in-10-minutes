# PowerShell implementation of Gauss's Easter Algorithm
# This allows us to run the Easter calculation without needing Lisp

param(
    [int]$Year = 2025
)

function Calculate-Easter {
    param([int]$Year)
    
    if ($Year -lt 1583 -or $Year -gt 4099) {
        throw "Year must be between 1583 and 4099"
    }
    
    # Gauss's Easter Algorithm
    $a = $Year % 19                          # Year's position in 19-year cycle
    $b = [Math]::Floor($Year / 100)          # Century
    $c = $Year % 100                         # Year of century
    $d = [Math]::Floor($b / 4)               # Number of leap centuries
    $e = $b % 4                              # Remainder of leap centuries
    $f = [Math]::Floor(($b + 8) / 25)        # Correction for moon's orbit
    $g = [Math]::Floor(($b - $f + 1) / 3)    # Correction for sun's orbit
    $h = (19 * $a + $b - $d - $g + 15) % 30  # Days to Paschal full moon
    $i = [Math]::Floor($c / 4)               # Number of leap years in century
    $k = $c % 4                              # Remainder of leap years
    $l = (32 + 2 * $e + 2 * $i - $h - $k) % 7  # Day of week correction
    $m = [Math]::Floor(($a + 11 * $h + 22 * $l) / 451)  # Correction for calendar
    $month = [Math]::Floor(($h + $l - 7 * $m + 114) / 31)  # Easter month
    $day = (($h + $l - 7 * $m + 114) % 31) + 1             # Easter day
    
    return @{
        Month = $month
        Day = $day
        MonthName = if ($month -eq 3) { "March" } else { "April" }
    }
}

function Test-KnownDates {
    Write-Host "🔍 Verifying Algorithm Accuracy" -ForegroundColor Yellow
    Write-Host "==============================" -ForegroundColor Gray
    
    $knownDates = @(
        @{Year = 1818; Month = 3; Day = 22; Note = "Earliest possible Easter"},
        @{Year = 2020; Month = 4; Day = 12; Note = ""},
        @{Year = 2021; Month = 4; Day = 4; Note = ""},
        @{Year = 2022; Month = 4; Day = 17; Note = ""},
        @{Year = 2023; Month = 4; Day = 9; Note = ""},
        @{Year = 2024; Month = 3; Day = 31; Note = ""},
        @{Year = 2025; Month = 4; Day = 20; Note = ""},
        @{Year = 2038; Month = 4; Day = 25; Note = "Latest possible Easter"}
    )
    
    $correct = 0
    $total = $knownDates.Count
    
    foreach ($testCase in $knownDates) {
        $calculated = Calculate-Easter -Year $testCase.Year
        $isCorrect = ($calculated.Month -eq $testCase.Month) -and ($calculated.Day -eq $testCase.Day)
        
        if ($isCorrect) {
            $status = "✅ CORRECT"
            $correct++
        } else {
            $status = "❌ WRONG"
        }
        
        $noteText = if ($testCase.Note) { " - $($testCase.Note)" } else { "" }
        Write-Host "$($testCase.Year): $($calculated.MonthName) $($calculated.Day) ($status)$noteText" -ForegroundColor $(if ($isCorrect) { "Green" } else { "Red" })
    }
    
    Write-Host ""
    Write-Host "Accuracy: $correct/$total ($([Math]::Round(100 * $correct / $total, 1))%)" -ForegroundColor Cyan
}

function Show-ExtremeCases {
    Write-Host "🎯 Extreme Easter Cases" -ForegroundColor Yellow
    Write-Host "======================" -ForegroundColor Gray
    Write-Host "Easter can fall between March 22 and April 25 in the Gregorian calendar." -ForegroundColor White
    Write-Host ""
    
    # Earliest possible
    $earliest = Calculate-Easter -Year 1818
    Write-Host "📅 EARLIEST POSSIBLE: March 22" -ForegroundColor Cyan
    Write-Host "   Example: Easter 1818 falls on $($earliest.MonthName) $($earliest.Day)" -ForegroundColor White
    Write-Host "   Next occurrence: 2285" -ForegroundColor White
    Write-Host ""
    
    # Latest possible
    $latest = Calculate-Easter -Year 2038
    Write-Host "📅 LATEST POSSIBLE: April 25" -ForegroundColor Cyan
    Write-Host "   Example: Easter 2038 falls on $($latest.MonthName) $($latest.Day)" -ForegroundColor White
    Write-Host "   Last occurrence: 1943" -ForegroundColor White
    Write-Host ""
    
    Write-Host "These extreme dates are rare - March 22 occurs roughly" -ForegroundColor White
    Write-Host "once every 200+ years, April 25 about every 95 years." -ForegroundColor White
}

function Show-YearRange {
    param([int]$StartYear = 2024, [int]$EndYear = 2026)
    
    Write-Host "🐰 Easter Dates using Gauss's Algorithm" -ForegroundColor Yellow
    Write-Host "=====================================" -ForegroundColor Gray
    
    for ($year = $StartYear; $year -le $EndYear; $year++) {
        $easter = Calculate-Easter -Year $year
        Write-Host "${year}: $($easter.MonthName) $($easter.Day)" -ForegroundColor Green
    }
}

# Main execution
Write-Host "🐰 Gauss's Easter Algorithm in PowerShell 🐰" -ForegroundColor Magenta
Write-Host "============================================" -ForegroundColor Gray
Write-Host ""

# Show current year's Easter
$currentEaster = Calculate-Easter -Year $Year
Write-Host "🐰 Easter ${Year} falls on $($currentEaster.MonthName) $($currentEaster.Day)" -ForegroundColor Green
Write-Host ""

# Show range of years
Show-YearRange -StartYear 2024 -EndYear 2026
Write-Host ""

# Show extreme cases
Show-ExtremeCases
Write-Host ""

# Verify algorithm
Test-KnownDates
Write-Host ""

Write-Host "📚 Algorithm Information:" -ForegroundColor Yellow
Write-Host "Carl Friedrich Gauss developed this algorithm in 1800." -ForegroundColor White
Write-Host "It uses pure mathematics to calculate Easter without astronomical observation." -ForegroundColor White
Write-Host "Valid for Gregorian calendar years 1583-4099." -ForegroundColor White