;;; Test Suite for Easter Calculator
;;; Comprehensive testing of Gauss's algorithm implementation

(defpackage :easter-tests
  (:use :common-lisp :easter-calculator)
  (:export #:run-all-tests))

(in-package :easter-tests)

(defparameter *extended-test-cases*
  '(;; Extreme edge cases - earliest and latest possible Easter dates
    (1818 3 22)   ; March 22, 1818 (earliest possible Easter ever)
    (2038 4 25)   ; April 25, 2038 (latest possible Easter)
    ;; 21st Century cases
    (2000 4 23)   ; April 23, 2000
    (2001 4 15)   ; April 15, 2001
    (2010 4 4)    ; April 4, 2010
    (2011 4 24)   ; April 24, 2011
    (2020 4 12)   ; April 12, 2020
    (2021 4 4)    ; April 4, 2021
    (2022 4 17)   ; April 17, 2022
    (2023 4 9)    ; April 9, 2023
    (2024 3 31)   ; March 31, 2024
    (2025 4 20)   ; April 20, 2025
    (2030 4 21)   ; April 21, 2030
    ;; Additional early March cases
    (1761 3 22)   ; March 22, 1761 (another earliest case)
    (2285 3 22)   ; March 22, 2285 (future earliest)
    ;; Additional late April cases  
    (1943 4 25)   ; April 25, 1943 (latest in 20th century)
    (2019 4 21)   ; April 21, 2019
    ;; Century boundary tests
    (1583 4 10)   ; April 10, 1583 (first valid Gregorian year)
    (1600 4 2)    ; April 2, 1600
    (1700 4 11)   ; April 11, 1700
    (1800 4 13)   ; April 13, 1800
    (1900 4 15)   ; April 15, 1900
    (2000 4 23)   ; April 23, 2000
    (2100 3 28))) ; March 28, 2100

(defun test-single-case (year expected-month expected-day)
  "Test a single Easter calculation case."
  (let ((result (calculate-easter year)))
    (and (= (first result) expected-month)
         (= (second result) expected-day))))

(defun run-accuracy-test ()
  "Run comprehensive accuracy test."
  (format t "~%🎯 Comprehensive Accuracy Test~%")
  (format t "=============================~%")
  (let ((passed 0)
        (failed 0))
    (dolist (test-case *extended-test-cases*)
      (let* ((year (first test-case))
             (expected-month (second test-case))
             (expected-day (third test-case))
             (success (test-single-case year expected-month expected-day)))
        (if success
            (progn
              (format t "✅ ~A: ~A ~A~%" 
                      year 
                      (month-name expected-month) 
                      expected-day)
              (incf passed))
            (progn
              (let ((actual (calculate-easter year)))
                (format t "❌ ~A: Expected ~A ~A, got ~A ~A~%" 
                        year 
                        (month-name expected-month) expected-day
                        (month-name (first actual)) (second actual)))
              (incf failed)))))
    (format t "~%Test Results: ~A passed, ~A failed~%" passed failed)
    (format t "Success rate: ~A%~%" 
            (if (> (+ passed failed) 0)
                (round (* 100 (/ passed (+ passed failed))))
                0))))

(defun test-edge-cases ()
  "Test edge cases and error conditions."
  (format t "~%🔍 Edge Case Testing~%")
  (format t "==================~%")
  
  ;; Test year boundaries
  (format t "Testing year boundaries...~%")
  
  ;; Valid boundary years
  (handler-case
    (progn
      (calculate-easter 1583)
      (format t "✅ Year 1583 (minimum): OK~%"))
    (error (e) (format t "❌ Year 1583 failed: ~A~%" e)))
  
  (handler-case
    (progn
      (calculate-easter 4099)
      (format t "✅ Year 4099 (maximum): OK~%"))
    (error (e) (format t "❌ Year 4099 failed: ~A~%" e)))
  
  ;; Invalid years
  (handler-case
    (progn
      (calculate-easter 1582)
      (format t "❌ Year 1582 should have failed~%"))
    (error (e) (format t "✅ Year 1582 correctly rejected: ~A~%" (type-of e))))
  
  (handler-case
    (progn
      (calculate-easter 4100)
      (format t "❌ Year 4100 should have failed~%"))
    (error (e) (format t "✅ Year 4100 correctly rejected: ~A~%" (type-of e)))))

(defun test-date-ranges ()
  "Test that all calculated dates fall within valid Easter range."
  (format t "~%📅 Date Range Validation~%")
  (format t "=======================~%")
  (let ((valid-count 0)
        (invalid-count 0)
        (test-years '(1600 1700 1800 1900 2000 2100 2200)))
    
    (dolist (year test-years)
      (let ((result (calculate-easter year)))
        (let ((month (first result))
              (day (second result)))
          (if (or (and (= month 3) (>= day 22))  ; March 22 or later
                  (and (= month 4) (<= day 25))) ; April 25 or earlier
              (progn
                (format t "✅ ~A: ~A ~A (valid range)~%" 
                        year (month-name month) day)
                (incf valid-count))
              (progn
                (format t "❌ ~A: ~A ~A (invalid range!)~%" 
                        year (month-name month) day)
                (incf invalid-count))))))
    
    (format t "~%Range validation: ~A valid, ~A invalid~%" 
            valid-count invalid-count)))

(defun performance-test ()
  "Test calculation performance."
  (format t "~%⚡ Performance Test~%")
  (format t "==================~%")
  (let ((start-time (get-internal-real-time))
        (iterations 1000))
    
    ;; Calculate Easter for 1000 random years
    (dotimes (i iterations)
      (let ((random-year (+ 1583 (random (- 4099 1583)))))
        (calculate-easter random-year)))
    
    (let ((end-time (get-internal-real-time))
          (time-units-per-second internal-time-units-per-second))
      (let ((elapsed-seconds (/ (- end-time start-time) time-units-per-second)))
        (format t "Calculated ~A Easter dates in ~,3F seconds~%" 
                iterations elapsed-seconds)
        (format t "Average: ~,6F seconds per calculation~%" 
                (/ elapsed-seconds iterations))))))

(defun mathematical-properties-test ()
  "Test mathematical properties of the algorithm."
  (format t "~%🧮 Mathematical Properties Test~%")
  (format t "==============================~%")
  
  ;; Test that Easter never falls on the same date two years in a row
  (let ((consecutive-same 0)
        (total-pairs 0))
    (loop for year from 2000 to 2020 do
          (let ((date1 (calculate-easter year))
                (date2 (calculate-easter (+ year 1))))
            (incf total-pairs)
            (when (equal date1 date2)
              (incf consecutive-same)
              (format t "⚠️  Same date for ~A and ~A: ~A ~A~%" 
                      year (+ year 1) 
                      (month-name (first date1)) (second date1)))))
    
    (format t "Consecutive identical dates: ~A out of ~A pairs~%" 
            consecutive-same total-pairs))
  
  ;; Test distribution between March and April
  (let ((march-count 0)
        (april-count 0))
    (loop for year from 2000 to 2099 do
          (let ((date (calculate-easter year)))
            (if (= (first date) 3)
                (incf march-count)
                (incf april-count))))
    
    (format t "Century distribution (2000-2099): ~A March, ~A April~%" 
            march-count april-count)
    (format t "March percentage: ~A%~%" 
            (round (* 100 (/ march-count (+ march-count april-count)))))))

(defun run-all-tests ()
  "Run complete test suite."
  (format t "🧪 Easter Calculator - Complete Test Suite~%")
  (format t "=========================================~%")
  
  (run-accuracy-test)
  (test-edge-cases)
  (test-date-ranges)
  (mathematical-properties-test)
  (performance-test)
  
  (format t "~%🎉 Test suite completed!~%"))