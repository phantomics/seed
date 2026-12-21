;;;; test/test-system.lisp
;;;;
;;;; Tests of seed.app.decimal's place among Seed's layers: a utility library for
;;;; Seed's applications (SEED-D131), it depends on no other system, so that
;;;; any layer may build on it.
;;;;
;;;; Pure: the tests read ASDF's definitions of systems, and load nothing.

(in-package #:seed.app.decimal.test)

(in-suite decimal-system)

(def-test the-library-depends-on-no-system ()
  "seed.app.decimal depends on no other system, so that any of Seed's layers, the
   form system's and the applications' alike, may build on it."
  (is (null (system-dependencies "seed.app.decimal"))))
