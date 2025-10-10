;;; Easter Date Calculator using Gauss's Algorithm
;;; Implementation in Common Lisp
;;; Author: Created with AI assistance
;;; Date: October 9, 2025

(defpackage :easter-calculator
  (:use :common-lisp)
  (:export #:calculate-easter
           #:easter-date-string
           #:test-easter-years))

(in-package :easter-calculator)

;;; Gauss's Easter Algorithm Implementation
;;; This algorithm calculates the date of Easter for any given year
;;; in the Gregorian calendar (valid for years 1583-4099)

(defun calculate-easter (year)
  "Calculate Easter date for given year using Gauss's algorithm.
   Returns (month day) where month is 3 for March, 4 for April."
  (when (or (< year 1583) (> year 4099))
    (error "Year must be between 1583 and 4099"))
  
  (let* ((a (mod year 19))                    ; Year's position in 19-year cycle
         (b (floor year 100))                 ; Century
         (c (mod year 100))                   ; Year of century
         (d (floor b 4))                      ; Number of leap centuries
         (e (mod b 4))                        ; Remainder of leap centuries
         (f (floor (+ b 8) 25))               ; Correction for moon's orbit
         (g (floor (+ b (- f) 1) 3))          ; Correction for sun's orbit
         (h (mod (+ (* 19 a) b (- d) (- g) 15) 30))  ; Days to Paschal full moon
         (i (floor c 4))                      ; Number of leap years in century
         (k (mod c 4))                        ; Remainder of leap years
         (l (mod (+ 32 (* 2 e) (* 2 i) (- h) (- k)) 7))  ; Day of week correction
         (m (floor (+ a (* 11 h) (* 22 l)) 451))     ; Correction for calendar
         (month (floor (+ h l (- (* 7 m)) 114) 31))  ; Easter month
         (day (+ 1 (mod (+ h l (- (* 7 m)) 114) 31)))) ; Easter day
    
    (list month day)))

(defun easter-date-string (year)
  "Return Easter date as a formatted string for given year."
  (let ((date (calculate-easter year)))
    (format nil "Easter ~A: ~A ~A" 
            year
            (if (= (first date) 3) "March" "April")
            (second date))))

(defun month-name (month-num)
  "Convert month number to name."
  (case month-num
    (3 "March")
    (4 "April")
    (otherwise "Unknown")))

(defun test-easter-years (&optional (start-year 2020) (end-year 2030))
  "Test Easter calculation for a range of years."
  (format t "~%🐰 Easter Dates using Gauss's Algorithm~%")
  (format t "=====================================~%")
  (loop for year from start-year to end-year
        do (let ((date (calculate-easter year)))
             (format t "~A: ~A ~A~%" 
                     year
                     (month-name (first date))
                     (second date)))))

;;; Historical verification data (known Easter dates)
(defparameter *known-easter-dates*
  '((1818 3 22)   ; March 22, 1818 (earliest possible Easter)
    (2020 4 12)   ; April 12, 2020
    (2021 4 4)    ; April 4, 2021
    (2022 4 17)   ; April 17, 2022
    (2023 4 9)    ; April 9, 2023
    (2024 3 31)   ; March 31, 2024
    (2025 4 20)   ; April 20, 2025
    (2038 4 25))) ; April 25, 2038 (latest possible Easter)

(defun verify-algorithm ()
  "Verify our algorithm against known Easter dates."
  (format t "~%🔍 Verifying Algorithm Accuracy~%")
  (format t "==============================~%")
  (let ((correct 0)
        (total (length *known-easter-dates*)))
    (dolist (test-case *known-easter-dates*)
      (let* ((year (first test-case))
             (expected-month (second test-case))
             (expected-day (third test-case))
             (calculated (calculate-easter year))
             (calculated-month (first calculated))
             (calculated-day (second calculated)))
        (if (and (= expected-month calculated-month)
                 (= expected-day calculated-day))
            (progn
              (format t "✅ ~A: ~A ~A (CORRECT)~%" 
                      year 
                      (month-name calculated-month) 
                      calculated-day)
              (incf correct))
            (format t "❌ ~A: Expected ~A ~A, got ~A ~A~%" 
                    year 
                    (month-name expected-month) expected-day
                    (month-name calculated-month) calculated-day))))
    (format t "~%Accuracy: ~A/~A (~A%)~%" 
            correct total 
            (round (* 100 (/ correct total))))))

;;; Interactive functions
(defun easter-for-year (year)
  "Calculate and display Easter date for a specific year."
  (handler-case
    (let ((date (calculate-easter year)))
      (format t "🐰 Easter ~A falls on ~A ~A~%" 
              year 
              (month-name (first date)) 
              (second date)))
    (error (e) 
      (format t "❌ Error: ~A~%" e))))

;;; Mathematical explanation
(defun explain-algorithm ()
  "Explain Gauss's Easter algorithm."
  (format t "~%📚 Gauss's Easter Algorithm Explanation~%")
  (format t "=====================================~%")
  (format t "Carl Friedrich Gauss developed this algorithm in 1800.~%")
  (format t "It calculates Easter Sunday using modular arithmetic.~%~%")
  (format t "Key concepts:~%")
  (format t "• Easter follows the first Sunday after the first full moon~%")
  (format t "  occurring on or after the vernal equinox (March 21)~%")
  (format t "• Uses 19-year Metonic cycle for lunar calculations~%")
  (format t "• Accounts for leap years and century corrections~%")
  (format t "• Valid for Gregorian calendar (1583-4099)~%~%")
  (format t "The algorithm involves 11 steps of modular arithmetic~%")
  (format t "to determine the exact date without astronomical observation.~%"))

;;; Special function to demonstrate extreme Easter dates
(defun show-extreme-cases ()
  "Demonstrate the earliest and latest possible Easter dates."
  (format t "~%🎯 Extreme Easter Cases~%")
  (format t "======================~%")
  (format t "Easter can fall between March 22 and April 25 in the Gregorian calendar.~%~%")
  
  ;; Earliest possible
  (format t "📅 EARLIEST POSSIBLE: March 22~%")
  (format t "   Example: ~A~%" (easter-date-string 1818))
  (format t "   Next occurrence: 2285~%~%")
  
  ;; Latest possible  
  (format t "📅 LATEST POSSIBLE: April 25~%")
  (format t "   Example: ~A~%" (easter-date-string 2038))
  (format t "   Last occurrence: 1943~%~%")
  
  (format t "These extreme dates are rare - March 22 occurs roughly~%")
  (format t "once every 200+ years, April 25 about every 95 years.~%"))

;;; Entry point function
(defun main ()
  "Main function demonstrating the Easter calculator."
  (format t "🐰 Gauss's Easter Algorithm in Common Lisp 🐰~%")
  (format t "==========================================~%~%")
  
  ;; Show current year's Easter
  (let ((current-year 2025))
    (easter-for-year current-year))
  
  ;; Test range of years
  (test-easter-years 2024 2026)
  
  ;; Show extreme cases
  (show-extreme-cases)
  
  ;; Verify against known dates
  (verify-algorithm)
  
  ;; Show explanation
  (explain-algorithm))