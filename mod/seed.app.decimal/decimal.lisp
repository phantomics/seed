;;;; decimal.lisp
;;;;
;;;; Exact decimals.  A number is kept as an exact rational, or as an integer
;;;; in units of a number of places — 1.23456 at five places is 123456 — so
;;;; that no value drifts through binary floating point, as figures' prices
;;;; are kept (SEED-D146).  Files and forms write readable decimals; a
;;;; decimal read as a float is recovered exactly from its shortest printed
;;;; form, which is the decimal written.  Moved here from seed.app.fin-chart,
;;;; for the form system to present and read decimals too (SEED-0028, step
;;;; B6).

(in-package #:seed.app.decimal)

(defparameter +most-decimal-places+ 18
  "The most decimal places a precision may have.")

(defun parse-decimal (text)
  "The exact rational TEXT writes in decimal — a sign, digits with a point
   among or after them, and an exponent — or NIL."
  (let ((text (string-trim " " text))
        (index 0))
    (labels ((peek () (and (< index (length text)) (char text index)))
             (digits ()
               (let ((start index))
                 (loop :while (and (peek) (digit-char-p (peek))) :do (incf index))
                 (subseq text start index))))
      (let ((sign (case (peek) (#\- (incf index) -1) (#\+ (incf index) 1) (t 1)))
            (whole (digits))
            (fraction (if (eql (peek) #\.) (progn (incf index) (digits)) ""))
            (exponent 0))
        (when (and (plusp (+ (length whole) (length fraction)))
                   (or (not (member (peek) '(#\e #\E #\d #\D #\f #\F)))
                       (progn (incf index)
                              (let ((exponent-sign (case (peek) (#\- (incf index) -1)
                                                     (#\+ (incf index) 1) (t 1)))
                                    (exponent-digits (digits)))
                                (and (plusp (length exponent-digits))
                                     (setf exponent (* exponent-sign
                                                       (parse-integer exponent-digits)))))))
                   (= index (length text)))
          (* sign
             (parse-integer (concatenate 'string "0" whole fraction))
             (expt 10 (- exponent (length fraction)))))))))

(defun exact-number (number)
  "NUMBER as an exact rational: a rational as it is, and a float as the
   decimal it is written as, by its shortest printed form, so that 61.8
   read as a float is 309/5 whatever float it was read as."
  (etypecase number
    (rational number)
    (float (let ((*read-default-float-format* (type-of number)))
             (or (parse-decimal (prin1-to-string number))
                 (error "The float ~s has no decimal form." number))))))

(defun decimal-places (rational)
  "The fewest decimal places that write RATIONAL exactly, or NIL if it needs
   more than +MOST-DECIMAL-PLACES+, as a third does."
  (loop :for places :from 0 :to +most-decimal-places+
        :when (integerp (* rational (expt 10 places)))
          :return places))

(defun to-units (number precision)
  "NUMBER, a real, in units of PRECISION decimal places, as an integer, or
   NIL if it has more decimal places than PRECISION."
  (let ((units (* (exact-number number) (expt 10 precision))))
    (and (integerp units) units)))

(defun decimal-number (rational)
  "RATIONAL as a number that prints as a readable decimal: an integer as it
   is; a rational that a decimal writes exactly, as the double float of that
   decimal, whose shortest printed form is the decimal; and any other
   rational, such as a third, as it is."
  (cond ((integerp rational) rational)
        ((let ((places (decimal-places rational)))
           (and places (<= (+ places (max 1 (ceiling (log (max 1 (abs rational)) 10)))) 15)))
         (float rational 1d0))
        (t rational)))

(defun from-units (units precision)
  "UNITS of PRECISION decimal places, as a number that prints as a readable
   decimal."
  (decimal-number (/ units (expt 10 precision))))

(defun units-text (units precision)
  "UNITS of PRECISION decimal places, as text with exactly that many places:
   39250 at 2 is 392.50.  Exact."
  (multiple-value-bind (whole fraction) (truncate (abs units) (expt 10 precision))
    (format nil "~:[~;-~]~d~:[.~v,'0d~;~2*~]"
            (minusp units) whole (zerop precision) precision fraction)))

(defun decimal-text (rational)
  "RATIONAL as text in decimal, with the fewest places that write it
   exactly — 118/5 is 23.6 — or NIL if no decimal of at most
   +MOST-DECIMAL-PLACES+ places writes it, as none writes a third."
  (let ((places (decimal-places rational)))
    (and places (units-text (* rational (expt 10 places)) places))))
