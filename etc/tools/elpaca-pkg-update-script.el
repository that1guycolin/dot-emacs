#!/usr/bin/env -S emacs --script
;;; -*- lexical-binding: t -*-

;;; Boilerplate:

(require 'cl-lib)
(require 'seq)

(declare-function elpaca--queued "elpaca")
(declare-function elpaca-fetch   "elpaca")
(declare-function elpaca-merge   "elpaca")
(declare-function elpaca-rebuild "elpaca")
(declare-function ghostel-module-compile "ghostel")
(declare-function pdf-tools-install "pdf-tools")

(defvar elpaca-menu-org-make-manual)
(defvar elpaca-builds-directory)

;;; Variables & Functions

(defgroup elpaca-pkg-update nil
  "Variables and functions for updating packages installed via Elpaca."
  :prefix "elpaca-pkg-update-"
  :group 'elpaca)

(defcustom elpaca-pkg-update-post-install-functions
  '((ghostel   . ghostel-module-compile)
    (pdf-tools . pdf-tools-install))
  "Alist mapping packages with functions to run after package is reinstalled."
  :group 'elpaca-pkg-update
  :type '(repeat (cons symbol function)))

(defcustom elpaca-pkg-update-possible-init-files
  '("~/.config/emacs/init.el" "~/.emacs.d/init.el" "~/.emacs")
  "Possible locations for `init.el'."
  :group 'elpaca-pkg-update
  :type '(repeat (path)))

(defun elpaca-pkg-update-script-message (format-string &rest args)
  "Print a message (FORMAT-STRING) to the terminal.

The message can be formatted as if you were using the standard elisp
function `message'; for example, to insert the value of a variable, include
\"%s\" in the FORMAT-STRING and include the variable in ARGS."
  (princ (apply #'format format-string args))
  (terpri))

(defun elpaca-pkg-update--update-pkg (pkg)
  "Fetch, merge, and rebuild elpaca package PKG."
  (elpaca-fetch pkg)
  (elpaca-merge pkg)
  (elpaca-rebuild pkg)
  (elpaca-pkg-update-script-message "Updated %s" pkg))

;;; Load config

(when-let* ((arg (car command-line-args-left)))
  (setq elpaca-pkg-update-possible-init-files
        (append `(,arg) elpaca-pkg-update-possible-init-files)))

(when-let* ((initf (seq-some
                    (lambda (file)
                      (and (file-exists-p file) file))
                    elpaca-pkg-update-possible-init-files)))
  (let* ((base (file-name-directory initf))
         (early (expand-file-name "early-init.el" base)))
    (when (file-exists-p early)
      (progn
        (load early)
        (elpaca-pkg-update-script-message "Loaded file: %s" early))))
  (progn
    (load initf)
    (elpaca-pkg-update-script-message "Loaded file: %s" initf)))




;;; Update Menus

(unless (boundp 'elpaca-menu-functions)
  (user-error "Elpaca is not your package manager"))
(elpaca-pkg-update-script-message "Updating elpaca menus...")
(run-hook-with-args 'elpaca-menu-functions 'update)
(elpaca-pkg-update-script-message "Menus updated")

;;; Update packages

(setq elpaca-menu-org-make-manual nil)
(let ((packages (sort (cl-delete-duplicates
                       (mapcar #'car (elpaca--queued)))
                      #'string<)))
  (mapc #'elpaca-pkg-update--update-pkg packages)
  (dolist (pkg (mapcar #'car elpaca-pkg-update-post-install-functions))
    (when (memq pkg packages)
      (let* ((post-func
              (cdr (assoc pkg
                          elpaca-pkg-update-post-install-functions)))
             (cmd (format "emacs --eval (progn (require %s) (%s))"
                          pkg post-func)))
        (shell-command cmd)))))

;; (cond
;;  ((and (memq 'pdf-tools packages)
;;        (memq 'ghostel packages))
;;   (elpaca-pkg-update--rebuild-ghostel
;;    #'elpaca-pkg-update--rebuild-epdfinfo))
;;  ((memq 'ghostel packages)
;;   (elpaca-pkg-update--rebuild-ghostel))
;;  ((memq 'pdf-tools packages)
;;   (elpaca-pkg-update--rebuild-epdfinfo)))

