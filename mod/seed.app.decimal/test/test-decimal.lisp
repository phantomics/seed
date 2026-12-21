;;;; test/test-decimal.lisp
;;;;
;;;; Tests of exact decimals: text read into exact rationals, written back
;;;; with the fewest places or a number of them, floats recovered as the
;;;; decimals they were written as, and numbers in units of a number of
;;;; places.
;;;;
;;;; Pure: the functions under test hold no state.

(in-package #:seed.app.decimal.test)

(in-suite decimal-text)

(def-test decimals-are-read-exactly ()
  "Decimal text is read as the exact rational it writes — a sign, digits
   with a point among or after them, and an exponent — and anything else as
   NIL."
  (assert-that (mapcar #'parse-decimal '("61.8" "-0.05" "+2." ".5" "1e3" " 7 " "1.5E-1"))
               (contains 309/5 -1/20 2 1/2 1000 7 3/20))
  (dolist (text '("" "." "-" "1.2.3" "abc" "1,5" "1e"))
    (is (null (parse-decimal text)) "~s" text)))

(def-test a-float-is-the-decimal-it-was-written-as ()
  "A float, single or double, is recovered as the decimal its shortest
   printed form writes: 61.8 is 309/5 whatever float it was read as."
  (is (= 309/5 (exact-number 61.8)))
  (is (= 309/5 (exact-number 61.8d0)))
  (is (= 7/2 (exact-number 7/2))))

(def-test decimals-are-written-as-exact-text ()
  "A value in units of a number of places is written with exactly that many
   places, and a rational with the fewest places that write it exactly, or
   not at all if no decimal does; text read back gives the number written."
  (assert-that (list (units-text 39250 2) (units-text -5 2) (units-text 7 0) (units-text -120 1))
               (contains "392.50" "-0.05" "7" "-12.0"))
  (assert-that (list (decimal-text 118/5) (decimal-text 100) (decimal-text -1/2) (decimal-text 0))
               (contains "23.6" "100" "-0.5" "0"))
  (is (null (decimal-text 1/3)))
  (dolist (units '(39250 -5 0 123456789))
    (is (= units (to-units (parse-decimal (units-text units 4)) 4)))))

(def-test numbers-are-kept-in-units-of-their-places ()
  "A number is held in units of a number of places, as an integer, if it has
   no more places than that, and is given back as a number that prints as a
   readable decimal."
  (is (= 123456 (to-units 1.23456 5)))
  (is (null (to-units 1.234 2)))
  (is (= 1.5d0 (from-units 15 1)))
  (is (= 7 (from-units 7 0)))
  (is (= 2 (decimal-places 1/4)))
  (is (null (decimal-places 1/3))))
