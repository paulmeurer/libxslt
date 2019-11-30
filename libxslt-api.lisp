(in-package :cl-libxslt)

(defcfun "fdopen" :ulong
  (fd :short)
  (mode :string))

(defcfun "fopen" :ulong
  (filename :string)
  (mode :string))

(defcfun ("close" fdclose) :ulong
  (fd :short))

(defcfun "fflush" :short
  (stream :ulong))

(defcfun ("xsltParseStylesheetFile" xslt-Parse-Stylesheet-File) :pointer
  (filename :string))

(defcfun ("xsltApplyStylesheet" xslt-Apply-Stylesheet) :pointer
  (xslt :pointer)
  (xml :pointer)
  (params :pointer))

(defcfun ("xmlParseFile" xml-Parse-File) :pointer
  (filename :string))

(defcfun ("xsltFreeStylesheet" xslt-Free-Stylesheet) :pointer
    (xslt :pointer))

(defcfun ("xmlFreeDoc" xml-Free-Doc) :pointer ;; ??
    (xml :pointer))

(defcfun ("xsltSaveResultToFd" xslt-Save-Result-To-Fd) :int ;; ??
  (fd :ulong)
  (res :pointer)
  (xslt :pointer))

(defcfun ("xsltSaveResultToFilename" xslt-Save-Result-To-Filename) :int ;; ??
  (filename :string)
  (res :pointer)
  (xslt :pointer))


#||
/*
 * Output, reuse libxml I/O buffers.
 */
XSLTPUBFUN int XSLTCALL		
    		xsltSaveResultTo		(xmlOutputBufferPtr buf,
						 xmlDocPtr result,
						 xsltStylesheetPtr style);
XSLTPUBFUN int XSLTCALL		
    		xsltSaveResultToFilename	(const char *URI,
						 xmlDocPtr result,
						 xsltStylesheetPtr style,
						 int compression);
XSLTPUBFUN int XSLTCALL		
    		xsltSaveResultToFile		(FILE *file,
						 xmlDocPtr result,
						 xsltStylesheetPtr style);
XSLTPUBFUN int XSLTCALL		
    		xsltSaveResultToFd		(int fd,
						 xmlDocPtr result,
						 xsltStylesheetPtr style);
XSLTPUBFUN int XSLTCALL             
    		xsltSaveResultToString          (xmlChar **doc_txt_ptr, 
                                                 int * doc_txt_len, 
                                                 xmlDocPtr result, 
                                                 xsltStylesheetPtr style);

||#

#+(and ccl (not windows) old)
(defun apply-stylesheet (xslt-file xml-file output-file)
  (with-open-file (stream output-file :direction :output :if-exists :supersede :if-does-not-exist :create)
    (declare (ignore stream))
    (let* ((xslt (xslt-parse-stylesheet-file (namestring (translate-logical-pathname xslt-file))))
	   (xml (xml-parse-file (namestring (translate-logical-pathname xml-file))))
	   (res (xslt-apply-stylesheet xslt xml (null-pointer)))
	   (fd (ccl::fd-open (ccl::native-translated-namestring
			      (namestring (translate-logical-pathname output-file)) )
			     (eval (read-from-string "#$O_WRONLY")))))
      (unwind-protect
	   (xslt-save-result-to-fd fd res xslt)
	(ccl::fd-close fd)
	(xslt-free-stylesheet xslt)
	(xml-free-doc res)
	(xml-free-doc xml)))))

#+(and ccl (not windows) test)
(defun apply-stylesheet (xslt-file xml-file output-file)
  (let ((ccl::*stderr* *standard-output*))
    (with-open-file (stream output-file :direction :output :if-exists :supersede :if-does-not-exist :create)
      (declare (ignore stream))
      (let* ((xslt (xslt-parse-stylesheet-file (namestring (translate-logical-pathname xslt-file))))
	     (xml (xml-parse-file (namestring (translate-logical-pathname xml-file))))
	     (res (debug (xslt-apply-stylesheet xslt xml (null-pointer))))
	     (fd (debug (ccl::fd-open (debug (ccl::native-translated-namestring
				(namestring (translate-logical-pathname output-file))) )
			       (eval (read-from-string "#$O_WRONLY"))))))
	(unwind-protect
	     (xslt-save-result-to-fd fd res xslt)
	  (ccl::fd-close fd)
	  (xslt-free-stylesheet xslt)
	  (xml-free-doc res)
	  (xml-free-doc xml))))))

#+test
(fdclose 2)

#+test
(defparameter *stderr-file* (fopen "/tmp/cclerr" "rw"))
#+test
(defun set-stderr () 
  (fdclose 2)
  (let ((stderr-file "/tmp/cclerr"))
    (with-open-file (stream stderr-file :direction :output :if-exists :supersede :if-does-not-exist :create)
      (setf *stderr-file* (debug (ccl::fd-open "/tmp/cclerr"
					       (eval (read-from-string "(logand #$O_RDWR #$O_CREAT)"
								       ;;"#$O_WRONLY"
								       )))))
      (fw::test-err))))
    
#+test
(set-stderr)

;; Returns NIL if a transformation error occurs.
;; The error message is difficult to capture because it is written to Unix stderr. Could be redirected 
;; to a file, but would not be thread safe.
;; output-file = NIL is useful for checking wellformedness of input
#+ccl
(defun apply-stylesheet (xslt-file xml-file &optional output-file)
  (let* ((xslt (xslt-parse-stylesheet-file (namestring (translate-logical-pathname xslt-file))))
	 (xml (xml-parse-file (namestring (translate-logical-pathname xml-file))))
	 (res (xslt-apply-stylesheet xslt xml (null-pointer))))
    (unwind-protect
	 (unless (null-pointer-p res)
	   (when output-file
	     (xslt-save-result-to-filename
	      (ccl::native-translated-namestring (namestring (translate-logical-pathname output-file)))
	      res xslt))
	   t)
      (xslt-free-stylesheet xslt)
      (xml-free-doc res)
      (xml-free-doc xml))))

#+sbcl
(defun apply-stylesheet (xslt-file xml-file &optional output-file)
  (print (list xslt-file xml-file output-file))
  (let* ((xslt (xslt-parse-stylesheet-file xslt-file #+orig (namestring (translate-logical-pathname xslt-file))))
	 (xml (xml-parse-file xml-file #+orig(namestring (translate-logical-pathname xml-file))))
	 (res (xslt-apply-stylesheet xslt xml (null-pointer))))
    (unwind-protect
	 (unless (null-pointer-p res)
	   (when output-file
	     (debug (xslt-save-result-to-filename
	      (debug output-file)
	      #+ignore
	      (debug (namestring (debug (translate-logical-pathname output-file)))) ;; hopefully enough…
	      res xslt)))
	   t)
      (xslt-free-stylesheet xslt)
      (xml-free-doc res)
      (xml-free-doc xml))))

#+allegro
(defun apply-stylesheet (xslt-file xml-file output-file)
  (with-open-file (stream output-file :direction :output :if-exists :supersede)
    ;;(declare (ignore stream))
    (let* ((xslt (xslt-parse-stylesheet-file (namestring (translate-logical-pathname xslt-file))))
	   (xml (xml-parse-file (namestring (translate-logical-pathname xml-file))))
	   (res (xslt-apply-stylesheet xslt xml (null-pointer))))
      (unwind-protect
	   (xslt-save-result-to-fd (excl::stream-output-fn stream) res xslt)
	;;(ccl::fd-close fd)
	(xslt-free-stylesheet xslt)
	(xml-free-doc res)
	(xml-free-doc xml)))))


#+test
(progn
  (process-run-function "xslt1"
			(lambda ()
			  (apply-stylesheet "projects:cl-libxslt;test.xsl" "projects:cl-libxslt;test.xml" "projects:cl-libxslt;test.html")))
  (process-run-function "xslt2"
			(lambda ()
			  (apply-stylesheet "projects:cl-libxslt;test.xsl" "projects:cl-libxslt;test.xml" "projects:cl-libxslt;test1.html")))
  (process-run-function "xslt3"
			(lambda ()
			  (apply-stylesheet "projects:cl-libxslt;test.xsl" "projects:cl-libxslt;test.xml" "projects:cl-libxslt;test2.html"))))



:eof
