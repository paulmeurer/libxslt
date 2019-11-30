(in-package :cl-libxslt)

;; *foreign-library-directories*

(define-foreign-library libxslt
  (:darwin
   (:default "/usr/lib/libxslt"))
  (:unix
   #+x86-64
   (:default "/usr/lib64/libxslt")
   #-x86-64
   (:default "/usr/lib/libxslt")))

(use-foreign-library libxslt)

:eof