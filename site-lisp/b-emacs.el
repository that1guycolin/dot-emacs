;;; b-emacs.el --- Global Settings -*- lexical-binding: t -*-

;;; Commentary:

;; Define global settings using a use-package sexp for the dummy "emacs"
;; package.

;;; Code:

(use-package emacs
  :ensure nil
  :demand t

  
;;; Load paths:

  :preface
  (defcustom that1guycolin/projects-directory nil
    "Directory containing active projects."
    :type 'directory
    :group 'that1guycolin)

  (defcustom that1guycolin/scripts-directory nil
    "Directory containing custom \\='one off' scripts."
    :type 'directory
    :group 'that1guycolin)

  (defconst that1guycolin/android-home
    "/data/data/com.termux/files/home"
    "Termux home directory on Android.")

  
;;; tabs-to-spaces
  
  (defun that1guycolin/untabify-buffer ()
    "Run `untabify' over current buffer."
    (interactive)
    (untabify (point-min) (point-max)))
  
  (defun that1guycolin/setup-untabify-save ()
    "Add `that1guycolin/untabify-buffer' to buffer-local hook."
    (add-hook 'after-save-hook #'that1guycolin/untabify-buffer nil t))


;;; side window
  (defun that1guycolin/toggle-side-window ()
    "Switch focus between a side window and the main window area.
If in a side window, return to the last used window.
If not in a side window, jump to the first found side window."
    (interactive)
    (let* ((side-window
            (cl-find-if
             (lambda (w) (window-parameter w 'window-side))
             (window-list))))
      (cond
       ((not side-window)
        (message "No side window found in this frame."))
       ((eq (selected-window) side-window)
        (select-window (get-mru-window nil nil t)))
       (t
        (select-window side-window)))))


;;; misc.

  (defun that1guycolin/insert-current-datetime (&optional words)
    "Insert the current time in the format \"YYYY-MM-DD HH:MM\".
With prefix argument, format the string \"DAY ## MON YYYY HH:MM:SS A/PM TZZ\"."
    (interactive "P")
    (let ((str (if words "%c" "%F %R")))
      (insert (format-time-string str))))
  
  (defun that1guycolin/check-parens-with-message ()
    "Run `check-parens'. Print a message when all parentheses match."
    (interactive)
    (when (not (check-parens))
      (message "All parentheses match!")))

  (defun that1guycolin/remove-eln-cache ()
    "Remove an accidentally created eln-cache from `user-emacs-directory'."
    (let ((cache-file (expand-file-name "eln-cache" user-emacs-directory)))
      (when (file-exists-p cache-file)
        (delete-directory cache-file t))))

  (defun that1guycolin/chezmoi-ediff-merge (dest src target)
    "Setup ediff for \\='chezmoi' to use as \"mergeTool\".

By default, \\`chezmoi merge\\` passes the following three arguments to
its merge tool: the DEST file (in \"$HOME\"), the SRC file (in
\"${XDG_DATA_HOME}/chezmoi\"), and the TARGET file (temporary)."
    (let ((done nil))
      (add-hook 'ediff-quit-hook (lambda () (setq done t)) nil t)
      (ediff-merge-files-with-ancestor dest target src nil src)
      (while (not done)
        (sit-for 0.1))))


;;; use-package

  :bind (("C-x TAB"   . completion-at-point)
         ("C-c d"     . that1guycolin/insert-current-datetime)
         ("C-c C-x"   . toggle-frame-maximized)
         ("C-c ("     . that1guycolin/check-parens-with-message)
         ("C-c #"     . display-line-numbers-mode)
         ("C-c C-#"   . global-display-line-numbers-mode)
         ("C-c C-$"   . restart-emacs)
         ("M-/"       . hippie-expand)
         ("M-0"       . that1guycolin/toggle-side-window))
  :hook ((elpaca-after-init . (lambda ()
                                (run-with-timer
                                 30 nil #'that1guycolin/remove-eln-cache)))
         (ibuffer-mode . hl-line-mode)
         (ibuffer-mode . ibuffer-auto-mode))
  :init (add-to-list 'default-frame-alist '(fullscreen . maximized))
  :custom
  (auth-source-pass-filename "~/.local/share/gopass/stores/root")
  (auto-save-visited-interval 60)
  (enable-recursive-minibuffers t)
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt))
  (native-comp-async-report-warnings-errors nil)
  (read-extended-command-predicate #'command-completion-default-include-p)
  (remember-data-file (no-littering-expand-etc-file-name "remember"))
  (sentence-end-double-space nil)
  (tab-always-indent 'complete)
  (text-mode-ispell-word-completion nil)
  (that1guycolin/projects-directory
   (that1guycolin/emacs-get-for-type
    (expand-file-name "~/projects")
    (expand-file-name "projects" that1guycolin/android-home)
    (expand-file-name "projects" that1guycolin/android-home)))
  (that1guycolin/scripts-directory
   (that1guycolin/emacs-get-for-type
    (expand-file-name "~/scripts")
    (expand-file-name "scripts" that1guycolin/android-home)
    (expand-file-name "scripts" that1guycolin/android-home)))
  (trusted-content
   (list (expand-file-name "early-init.el" user-emacs-directory)
         (expand-file-name "init.el" user-emacs-directory)))
  :config
  (setopt auth-sources '("secrets:Login" password-store))
  (mapc (lambda (f) (add-to-list 'trusted-content f))
        (directory-files (expand-file-name "site-lisp" user-emacs-directory)
                         t "\\.el\\'"))
  (abbrev-mode 1)
  (auto-save-visited-mode 1)
  (context-menu-mode 1)
  (which-key-mode 1))


(provide 'b-emacs)
;;; b-emacs.el ends here
