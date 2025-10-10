{- |
   Easter Date Calculator using Gauss's Algorithm
   Implementation in Haskell
   
   Haskell's pure functional programming paradigm and mathematical elegance
   make it perfect for implementing Gauss's 1800 Easter algorithm.
   
   Author: Created with AI assistance
   Date: October 9, 2025
-}

module EasterCalculator where

import Data.List (intercalate)
import Text.Printf (printf)

-- | Easter date representation
data EasterDate = EasterDate
  { month :: Int    -- 3 for March, 4 for April
  , day   :: Int    -- Day of month (1-31)
  } deriving (Eq, Show)

-- | Convert month number to name
monthName :: Int -> String
monthName 3 = "March"
monthName 4 = "April"
monthName _ = "Unknown"

-- | Format Easter date as string
formatEasterDate :: Int -> EasterDate -> String
formatEasterDate year (EasterDate m d) = 
  printf "🐰 Easter %d falls on %s %d" year (monthName m) d

-- | Gauss's Easter Algorithm Implementation
-- Pure functional implementation using Haskell's mathematical elegance
calculateEaster :: Int -> Either String EasterDate
calculateEaster year
  | year < 1583 || year > 4099 = Left "Year must be between 1583 and 4099"
  | otherwise = Right $ EasterDate easterMonth easterDay
  where
    -- Gauss's algorithm steps in pure functional style
    a = year `mod` 19                    -- Year's position in 19-year Metonic cycle
    b = year `div` 100                   -- Century number
    c = year `mod` 100                   -- Year within century
    d = b `div` 4                        -- Leap century calculation
    e = b `mod` 4                        -- Century leap remainder
    f = (b + 8) `div` 25                 -- Moon's orbit correction
    g = (b - f + 1) `div` 3              -- Sun's orbit correction
    h = (19 * a + b - d - g + 15) `mod` 30  -- Days to Paschal full moon
    i = c `div` 4                        -- Century leap years
    k = c `mod` 4                        -- Century leap remainder
    l = (32 + 2 * e + 2 * i - h - k) `mod` 7  -- Day of week correction
    m = (a + 11 * h + 22 * l) `div` 451       -- Calendar correction
    easterMonth = (h + l - 7 * m + 114) `div` 31  -- Final month calculation
    easterDay = (h + l - 7 * m + 114) `mod` 31 + 1  -- Final day calculation

-- | Calculate Easter for a year, handling errors gracefully
easterForYear :: Int -> IO ()
easterForYear year = 
  case calculateEaster year of
    Left err -> putStrLn $ "❌ Error: " ++ err
    Right date -> putStrLn $ formatEasterDate year date

-- | Test Easter calculation for a range of years
testEasterYears :: Int -> Int -> IO ()
testEasterYears startYear endYear = do
  putStrLn "🐰 Easter Dates using Gauss's Algorithm"
  putStrLn "====================================="
  mapM_ testYear [startYear..endYear]
  where
    testYear year = case calculateEaster year of
      Left _ -> putStrLn $ show year ++ ": Error"
      Right (EasterDate m d) -> 
        putStrLn $ printf "%d: %s %d" year (monthName m) d

-- | Verification data - known Easter dates for testing
verificationData :: [(Int, EasterDate, String)]
verificationData = 
  [ (1818, EasterDate 3 22, "Earliest possible Easter")
  , (2020, EasterDate 4 12, "Recent year")
  , (2021, EasterDate 4 4,  "Recent year")
  , (2022, EasterDate 4 17, "Recent year") 
  , (2023, EasterDate 4 9,  "Recent year")
  , (2024, EasterDate 3 31, "Recent year")
  , (2025, EasterDate 4 20, "Current year")
  , (2038, EasterDate 4 25, "Latest possible Easter")
  ]

-- | Verify algorithm accuracy against known dates
verifyAlgorithm :: IO ()
verifyAlgorithm = do
  putStrLn "🔍 Verifying Algorithm Accuracy"
  putStrLn "=============================="
  results <- mapM verifyYear verificationData
  let correctCount = length $ filter id results
  let totalCount = length results
  let accuracy = fromIntegral correctCount / fromIntegral totalCount * 100
  putStrLn ""
  printf "Accuracy: %d/%d (%.1f%%)\n" correctCount totalCount accuracy
  where
    verifyYear (year, expected, note) = do
      case calculateEaster year of
        Left _ -> do
          putStrLn $ printf "❌ %d: Error calculating" year
          return False
        Right calculated -> do
          let correct = calculated == expected
          let status = if correct then "✅ CORRECT" else "❌ WRONG"
          let noteText = if null note then "" else " - " ++ note
          putStrLn $ printf "%d: %s %d (%s)%s" 
            year (monthName $ month calculated) (day calculated) status noteText
          return correct

-- | Show extreme Easter cases with mathematical explanation
showExtremeCases :: IO ()
showExtremeCases = do
  putStrLn "🎯 Extreme Easter Cases"
  putStrLn "======================"
  putStrLn "Easter can fall between March 22 and April 25 in the Gregorian calendar."
  putStrLn ""
  
  -- Earliest possible case
  case calculateEaster 1818 of
    Right (EasterDate m d) -> do
      putStrLn "📅 EARLIEST POSSIBLE: March 22"
      printf "   Example: Easter 1818 falls on %s %d\n" (monthName m) d
      putStrLn "   Next occurrence: 2285"
      putStrLn ""
    Left _ -> putStrLn "Error calculating earliest case"
  
  -- Latest possible case  
  case calculateEaster 2038 of
    Right (EasterDate m d) -> do
      putStrLn "📅 LATEST POSSIBLE: April 25"
      printf "   Example: Easter 2038 falls on %s %d\n" (monthName m) d
      putStrLn "   Last occurrence: 1943"
      putStrLn ""
    Left _ -> putStrLn "Error calculating latest case"
  
  putStrLn "These extreme dates are rare - March 22 occurs roughly"
  putStrLn "once every 200+ years, April 25 about every 95 years."

-- | Explain Gauss's algorithm with mathematical context
explainAlgorithm :: IO ()
explainAlgorithm = do
  putStrLn "📚 Gauss's Easter Algorithm Explanation"
  putStrLn "======================================"
  putStrLn "Carl Friedrich Gauss developed this algorithm in 1800."
  putStrLn "It calculates Easter Sunday using modular arithmetic."
  putStrLn ""
  putStrLn "Key concepts:"
  putStrLn "• Easter follows the first Sunday after the first full moon"
  putStrLn "  occurring on or after the vernal equinox (March 21)"
  putStrLn "• Uses 19-year Metonic cycle for lunar calculations"
  putStrLn "• Accounts for leap years and century corrections"
  putStrLn "• Valid for Gregorian calendar (1583-4099)"
  putStrLn ""
  putStrLn "The algorithm involves 11 steps of modular arithmetic"
  putStrLn "to determine the exact date without astronomical observation."
  putStrLn ""
  putStrLn "🎓 Haskell's Advantages for Mathematical Programming:"
  putStrLn "• Pure functions mirror mathematical function definitions"
  putStrLn "• Pattern matching enables clear algorithmic expression"
  putStrLn "• Type safety prevents mathematical errors at compile time"
  putStrLn "• Lazy evaluation allows infinite mathematical sequences"
  putStrLn "• Immutability ensures mathematical referential transparency"

-- | Main demonstration function
main :: IO ()
main = do
  putStrLn "🐰 Gauss's Easter Algorithm in Haskell 🐰"
  putStrLn "========================================="
  putStrLn ""
  
  -- Show current year's Easter
  easterForYear 2025
  putStrLn ""
  
  -- Test range of years
  testEasterYears 2024 2026
  putStrLn ""
  
  -- Show extreme cases
  showExtremeCases
  putStrLn ""
  
  -- Verify algorithm accuracy
  verifyAlgorithm
  putStrLn ""
  
  -- Explain the algorithm
  explainAlgorithm

-- | Helper function for interactive use - calculate and display Easter for any year
easter :: Int -> IO ()
easter = easterForYear

-- | Helper function for interactive use - test multiple years
easterRange :: Int -> Int -> IO ()
easterRange = testEasterYears