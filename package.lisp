(in-package :cl-user)

#+ignore
(defpackage #:cl-fst-internal
  (:use))
   
(defpackage #:cl-libxslt
  (:export #:apply-stylesheet)
  (:use #:cl #:cffi #:acl-compat.mp))

:eof