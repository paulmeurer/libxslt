(in-package :cl-user)

(asdf:defsystem cl-libxslt
  :depends-on (cffi acl-compat)
  :serial t
  :components
  ((:file "package")
   (:file "load-libxslt")
   (:file "libxslt-api")
   ;;(:file "cl-libxslt")
   ))
