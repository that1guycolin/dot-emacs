;;; c-org.el --- Latest Org -*- lexical-binding: t -*-

;;; Commentary:

;; Load the latest version of Org rather than the built-in version.

;;; Code:

(defvar elpaca-menu-org-make-manual nil)
(setq   elpaca-menu-org-make-manual nil)

(declare-function flycheck-select-checker "flycheck")
(declare-function sly-eval "sly")
(defvar org-id-prefix)

(use-package org
  :ensure (org (that1guycolin/emacs-set-for-type (:wait t) nil nil))
  :demand t

  
;;; Org task sequences
  
  :preface
  (defconst that1guycolin/org-keywords--tasks
    '(sequence "TODO(t)" "NEXT(n!)" "WAIT(w@/!)" "|"
               "DONE(d!)" "CANCELLED(c@)")
    "Keyword sequence with names based on the getting-things-done method.
Their implementation in this config is far less strict than traditional GTD.")

  (defconst that1guycolin/org-keywords--ideas
    '(sequence "IDEA(i)" "PLANNING(p!)" "IMPLEMENTATION(m!)" "|"
               "COMPLETE(e!)" "ABANDONED(a@)")
    "Keyword sequence for turning dreams into reality.")

  (defconst that1guycolin/org-keywords--daily
    '(sequence "UPCOMING(u)" "TODAY(y!)" "|" "COMPLETE(e!)")
    "Keyword sequence for daily tasks.")

  (defconst that1guycolin/org-keywords--someday
    '(sequence "SOMEDAY(s)" "RESEARCH(h!)" "|" "NEVER(v@)")
    "Keyword sequence to track things you might do \"someday\".
Note the absence of a \\='completed' keyword; objects from this pipeline
move to either the \"tasks\" or the \"ideas\" pipeline to then be
completed.")

  (defconst that1guycolin/org-keywords--reading-list
    '(sequence "TO READ(r)" "READING(R!)" "|" "FINISHED(f)" "UNREAD(u@)")
    "Keyword sequence to track books to read.")

  (defconst that1guycolin/org-keywords--media-download
    '(sequence "TAGGED(g)" "|" "DOWNLOADED(w)" "IGNORED(I@)")
    "Keyword sequence to track media downloads.")

  
;;; Capture Templates
  
  (defconst that1guycolin/org-templates--task
    '("t" "Task" entry (file "tasks-to-do/tasks.org")
      "* TODO %^{Title}\n:PROPERTIES:\n:CREATED: %U\n:END:\n- %?"
      :empty-lines 1
      :kill-buffer t))

  (defconst that1guycolin/org-templates--event
    '("e" "Event" entry (file+olp+datetree "calendar.org")
      "** %^{Event Name/Description} %?\n<%^{Future Date}t>"
      :time-prompt t
      :tree-type (year month day)
      :kill-buffer t))

  (defconst that1guycolin/org-templates--idea
    '("i" "Idea" entry (file "tasks-to-do/ideas.org")
      "* IDEA %^{Title}\n:PROPERTIES:\n:CREATED: %U\n:END:\n** %?"
      :empty-lines 1
      :kill-buffer t))

  (defconst that1guycolin/org-templates--daily-today
    '("d" "Daily Task" entry
      (file+olp+datetree "tasks-to-do/daily.org")
      "** TODAY %?\nSCHEDULED: <%<%Y-%m-%d %a>>"
      :tree-type (year month week day)
      :kill-buffer t))

  (defconst that1guycolin/org-templates--daily-future
    '("f" "Daily Task (Future)" entry
      (file+olp+datetree "tasks-to-do/daily.org")
      "** UPCOMING %?\nSCHEDULED: <%^{Future Date}t>"
      :time-prompt t
      :tree-type (year month week day)
      :kill-buffer t))

  (defconst that1guycolin/org-templates--someday
    '("s" "Someday" entry (file "tasks-to-do/someday.org")
      "* SOMEDAY %^{Title}\n:PROPERTIES:\n:CREATED: %U\n:END:\n- %?"
      :empty-lines 1
      :kill-buffer t))

  (defconst that1guycolin/org-templates--reading-list
    '("b" "Book" entry (file "tasks-to-do/reading-list.org")
      "* TO READ Title: %^{Title}\nAuthor: %?\nComments: "
      :empty-lines 1
      :kill-buffer t))

  (defconst that1guycolin/org-templates--media-download
    '("v" "Media" entry (file "tasks-to-do/media-download.org")
      "* TAGGED Title: %^{Title}
#+begin_src lisp
(#S(vd:remote-video-object
  :status :todo
  :method :
  :url \"%^{URL}\"
  :title \"%\\1\"
  :performers \"%^{Performers}\"
  :studio \"%^{Studio}\"))
#+end_src"
      :empty-lines 1
      :kill-buffer t))

  
;;; `org-id-prefix' functions.
  
  (defun that1guycolin/org-id--prefix-slug (s)
    "Turn S into a safe(-ish) `org-id-prefix'."
    (when s
      (replace-regexp-in-string
       "-+" "-"
       (replace-regexp-in-string
        "[^[:alnum:]_]+" "-"
        (downcase s)))))

  (defun that1guycolin/current-buffer-parent-dir ()
    "Return parent directory name for current buffer."
    (when buffer-file-name
      (file-name-nondirectory
       (directory-file-name
        (file-name-directory buffer-file-name)))))

  (defun that1guycolin/org-id--context-prefix ()
    "Return `org-id-prefix' based on node level."
    (cond
     ((org-before-first-heading-p)
      (that1guycolin/current-buffer-parent-dir))
     ((save-excursion
        (org-back-to-heading t)
        (= (org-outline-level) 1))
      (when buffer-file-name
        (file-name-base buffer-file-name)))
     (t
      (save-excursion
        (org-back-to-heading t)
        (when (org-up-heading-safe)
          (org-get-heading t t t t))))))

  (defun that1guycolin/org-dynamic-id (orig-fn &rest args)
    "Dynamically compute org-id-prefix' each time an ID is created.
Designed to override ORIG-FN `org-id-new' (accepting the same ARGS) when
creating org nodes."
    (let ((org-id-prefix
           (if (eq major-mode 'org-mode)
               (or (that1guycolin/org-id--prefix-slug
                    (that1guycolin/org-id--context-prefix))
                   org-id-prefix)
             (that1guycolin/current-buffer-parent-dir))))
      (if (eq major-mode 'org-mode)
          (cond
           ((org-before-first-heading-p) (apply orig-fn args))
           ((save-excursion (org-back-to-heading t))
            (format "%s:%s" org-id-prefix
                    (that1guycolin/org-id--prefix-slug
                     (org-get-heading t t t t))))
           (t
            (save-excursion
              (org-back-to-heading t)
              (when (org-up-heading-safe)
                (org-get-heading t t t t)))))
        (apply orig-fn args))))


;;; Custom header settings
  
  (defun that1guycolin/org--get-heading-location ()
    "In an org-mode buffer, prompt user to pick a scope.
The scope could be the entire buffer or a heading within that buffer.
For entire buffer, return the top of the buffer."
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (let* ((doc-option `(,(buffer-name) . document))
           (heading-options
            (org-map-entries
             (lambda ()
               (let* ((path (org-get-outline-path t t))
                      (heading (org-get-heading t t t t))
                      (display (string-join
                                (append path (list heading)) " / ")))
                 (cons display (point))))
             nil 'file))
           (options (cons doc-option heading-options))
           (choice (completing-read "Location: " options nil t))
           (location (cdr (assoc choice options))))
      (if (eq location 'document)
          (point-min)
        location)))

  (defun that1guycolin/org-id-all-headings (&optional level)
    "Ensure an ID exists for all headings in the current Org buffer.
Optionally, specify only headings up-to-and-including LEVEL."
    (interactive
     (list
      (and current-prefix-arg
           (string-to-number
            (read-string "Generate IDs up to header level... : ")))))
    (if level
        (message "Generating IDs through header level %d for %s"
                 level buffer-file-name)
      (message "Generating IDs for %s" buffer-file-name))
    (let* ((numeric-level (cond
                           ((integerp level) level)
                           ((consp level) (car level))
                           (t nil)))
           (match-str (when numeric-level
                        (format "LEVEL<=%d" numeric-level))))
      (org-map-entries #'org-id-get-create match-str 'file)))

  (defun that1guycolin/org--update-last-edit-dt ()
    "Update value of \\=`LAST_EDIT' header in the active Org buffer.
The new value is the current date & time in this format:
YYYY-MM-DD DAY HH:MM:ss (e.g., 2026-03-15 SUN 14:24:06)"
    (when (eq major-mode 'org-mode)
      (save-excursion
        (goto-char (point-min))
        (when (re-search-forward "^#\\+LAST_EDIT:[ \t].*$" nil t)
          (replace-match
           (format-time-string
            "#+LAST_EDIT: [%Y-%m-%d %a %H:%M:%S]"))))))
  (add-hook 'before-save-hook #'that1guycolin/org--update-last-edit-dt)

  (defun that1guycolin/org-top-drawer-p ()
    "Return non-nil if the current file begins with a property drawer."
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (save-excursion
      (goto-char (point-min))
      (looking-at org-property-drawer-re)))

  (defun that1guycolin/org--goto-drawer-end ()
    "Go to the end of a properties drawer and insert a new line.
The function ends with the cursor on the new line."
    (goto-char (point-min))
    (while (looking-at org-property-drawer-re)
      (search-forward ":END:")
      (unless (bolp)
        (insert "\n"))))

  (defun that1guycolin/org--top-drawer-id ()
    "Return ID from a top-of-file-property-drawer, or nil."
    (if (that1guycolin/org-top-drawer-p)
        (save-restriction
          (org-fold-show-all)
          (narrow-to-region (match-beginning 0) (match-end 0))
          (goto-char (point-min))
          (when (re-search-forward "^:ID:[ \t]+\\(.+\\)$" nil t)
            (string-trim (match-string 1))))
      nil))

  (defun that1guycolin/org--gen-header (title author id)
    "Insert a custom header block with TITLE, AUTHOR & ID."
    (insert "#+TITLE: " title
            "\n#+AUTHOR: " author
            "\n#+CREATED_DATE: " (format-time-string "[%Y-%m-%d %a %H:%M:%S]")
            "\n#+LAST_EDIT: "
            "\n#+ID: " id
            "\n#+FILETAGS: "))

  (defun that1guycolin/org--header-count ()
    "Return the number of headings in the current buffer."
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (let ((count 0))
      (org-map-entries
       (lambda () (setq count (1+ count)))
       nil 'file)
      count))


;;; Insert objects
  
  (defun that1guycolin/org-insert-properties-drawer (&optional choice)
    "Create org properties drawer at an interactively-selected heading."
    (interactive "p")
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (if (and (not (= (that1guycolin/org--header-count) 0))
             choice)
        (goto-char (that1guycolin/org--get-heading-location))
      (goto-char (point-min)))
    (let ((id (org-id-get-create)))
      (unless (org-entry-get nil "CREATED")
        (org-entry-put nil "CREATED"
                       (format-time-string "[%Y-%m-%d %a %H:%M:%S]")))
      id))

  (defun that1guycolin/org--header-properties (title author)
    "Generate a header block and properties drawer at the same time.
The header block will contain TITLE and AUTHOR information."
    (let ((id (that1guycolin/org-insert-properties-drawer nil)))
      (that1guycolin/org--goto-drawer-end)
      (that1guycolin/org--gen-header title author id)))

  (defun that1guycolin/org-insert-header-block (title author)
    "Insert a header block at the top of the current document.
If there is a properties drawer at the top, the header block will go
underneath it. The header block will contain the following fields:
\\='TITLE:', \\='AUTHOR:', \\='CREATED_DATE:', \\='LAST_EDITED:', \\='ID:', \\='FILETAGS:'."
    (interactive
     (list (read-string "Title: " (file-name-base (buffer-name)))
           (let ((default "Colin Loeffler (that1guycolin)"))
             (read-string (format "Author [DEFAULT: \"%s\"]: " default)
                          nil nil default))))
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (if (that1guycolin/org-top-drawer-p)
        (let ((existing-id (that1guycolin/org--top-drawer-id)))
          (if existing-id
              (progn
                (that1guycolin/org--goto-drawer-end)
                (that1guycolin/org--gen-header title author existing-id)))
          (progn
            (goto-char (point-min))
            (let ((new-id (org-id-get-create)))
              (that1guycolin/org--goto-drawer-end)
              (that1guycolin/org--gen-header title author new-id))))
      (that1guycolin/org--header-properties title author)))

  (defun that1guycolin/org-insert-src-block (lang)
    "Insert a block structure of the type #+begin_src LANG/#+end_src."
    (interactive
     (list
      (completing-read "Language: "
                       (mapcar #'car org-src-lang-modes) nil t)))
    (org-insert-structure-template "src")
    (insert lang "\n"))

  (defvar-keymap that1guycolin/org-insert-block-map
    :doc "Keymap of functions for inserting or editing org blocks.
    Blocks include headers, drawers, or source code."
    "h" #'that1guycolin/org-insert-header-block
    "d" #'that1guycolin/org-insert-properties-drawer
    "s" #'that1guycolin/org-insert-src-block)
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements that1guycolin/org-insert-block-map
      "h" "Header Block"
      "d" "Properties Drawer"
      "s" "Source Block"))


;;; Hide objects
  
  (defvar-local that1guycolin/org-inline-source-hidden nil
    "Non-nil when inline source blocks and results are currently hidden.")

  (defconst that1guycolin/org-inline-source-regexp
    (concat
     "\\(?:^\\|[^[:alnum:]]\\)"    ; Must be preceded by non-word char (or bol)
     "\\(src_[A-Za-z0-9-]+?"       ; (1) "src_" + language name...
     "\\(?:\\[[^][\n]*\\]\\)?"     ;     ...+ optional [header args]...
     "{\\)"                        ;     ...+ the opening brace
     "\\([^}\n]*\\)"               ; (2) the inline code
     "\\(}\\)")                    ; (3) the closing brace
    "Matches an Org inline source block. Groups 1 and 3 are the delimiters to
    conceal: Group 2 is the body to leave visible.")

  (defun that1guycolin/org-inline-source-toggle-visibility ()
    "If inline source blocks and results are currently visible, hide them.
If they are currently hidden, make them visible. Thanks to Reddit user
\\='hogmannn' for the inspiration for this function:
\"https://www.reddit.com/r/emacs/comments/1i1exdt/hiding_inline_src_in_org/\"."
    (interactive)
    (if that1guycolin/org-inline-source-hidden
        ;; Unhide if hidden
        (progn
          (remove-overlays (point-min) (point-max)
                           'that1guycolin/org-inline-source t)
          (setq that1guycolin/org-inline-source-hidden nil)
          (message "Inline source block delimiters are now visible"))
      (save-excursion
        (goto-char (point-min))
        ;; Hide if not hidden
        (while (re-search-forward that1guycolin/org-inline-source-regexp nil t)
          (dolist (grp '(1 3))
            (let ((ov (make-overlay (match-beginning grp) (match-end grp))))
              (overlay-put ov 'display "")
              (overlay-put ov 'that1guycolin/org-inline-source t)))))
      (setq that1guycolin/org-inline-source-hidden t)
      (message "Inline source block delimiters are now hidden")))


;;; Misc. functions

  (defun that1guycolin/org-from-md-region (start end)
    "Convert region (from START to END) from markdown to org."
    (interactive "r")
    (shell-command-on-region start end
                             "pandoc -f markdown -t org" t t))

  (defun that1guycolin/org-from-md-buffer ()
    "Convert buffer from markdown to org syntax."
    (interactive)
    (that1guycolin/org-from-md-region (point-min) (point-max)))
  
  (defun that1guycolin/org-convert-md-links ()
    "Convert all md-formatted links in the current buffer to org-style."
    (interactive)
    (unless (eq major-mode 'org-mode)
      (user-error "This buffer is not in org mode"))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "\\[\\([^]]+\\)\\](\\([^)]+\\))" nil t)
        (replace-match "[[\\2][\\1]]" nil nil))))

  
;;; Bind:
  
  :bind (:map org-mode-map
              ("C-c l"   . org-insert-link)
              ("C-c C-l"  . org-toggle-link-display)
              ("C-c C-h" . that1guycolin/org-id-all-headings)
              ("C-c C-q" . org-set-tags-command)
              ("C-c _"   . that1guycolin/org-inline-source-toggle-visibility))
  :bind-keymap ("C-c o" .  that1guycolin/org-functions-map)
  :hook ((org-mode . flycheck-mode)
         (org-mode . (lambda ()
                       (flycheck-select-checker 'org-lint))))
  :mode (("\\.org\\'"   . org-mode)
         ("\\.notes\\'" . org-mode))
  :functions (org-back-to-heading
              org-before-first-heading-p org-entry-get org-entry-put
              org-fold-show-all org-get-heading org-get-outline-path
              org-id-get-create org-id-new org-insert-structure-template
              org-map-entries org-outline-level org-up-heading-safe)
  :defines (org-agenda-files org-babel-default-header-args:zsh
                             org-babel-lisp-eval-fn org-directory
                             org-mode-map)


;;; Init/Custom:

  :init (setq org-directory
              (that1guycolin/emacs-get-for-type
               (expand-file-name "~/org/")
               "/storage/emulated/0/Documents/org/"
               "/storage/emulated/0/Documents/org/"))
  :custom
  (org-agenda-files
   (directory-files (expand-file-name "tasks-to-do/" org-directory) t
                    directory-files-no-dot-files-regexp))
  (org-agenda-diary-file (expand-file-name "diary.org" org-directory))
  (org-archive-location
   (expand-file-name
    (format-time-string "archive/%Y.org::datetree/* %%s") org-directory))
  (org-capture-templates
   (list that1guycolin/org-templates--task
         that1guycolin/org-templates--event
         that1guycolin/org-templates--idea
         that1guycolin/org-templates--daily-today
         that1guycolin/org-templates--daily-future
         that1guycolin/org-templates--someday
         that1guycolin/org-templates--reading-list
         that1guycolin/org-templates--media-download))
  (org-clock-clocked-in-display 'mode-line)
  (org-clock-idle-time 15)
  (org-clock-into-drawer t)
  (org-confirm-babel-evaluate nil)
  (org-default-notes-file (expand-file-name "tasks/tasks.org" org-directory))
  (org-edit-src-content-indentation 0)
  (org-id-locations-file (expand-file-name ".id-locations" org-directory))
  (org-id-method 'org)
  (org-id-prefix "default")
  (org-insert-mode-line-in-empty-file t)
  (org-log-done 'time)
  (org-log-into-drawer t)
  (org-startup-align-all-tables t)
  (org-startup-folded 'show2levels)
  (org-todo-keywords
   (list that1guycolin/org-keywords--tasks that1guycolin/org-keywords--ideas
         that1guycolin/org-keywords--daily that1guycolin/org-keywords--someday
         that1guycolin/org-keywords--reading-list
         that1guycolin/org-keywords--media-download))
  (org-todo-keyword-faces
   '(("IDEA"           . (:foreground "gold"            :weight bold))
     ("PLANNING"       . (:foreground "orange"          :weight bold))
     ("IMPLEMENTATION" . (:foreground "cornflower blue" :weight bold))
     ("TODO"           . (:foreground "purple"          :weight bold))
     ("NEXT"           . (:foreground "deep sky blue"   :weight bold))
     ("WAIT"           . (:foreground "plum"            :weight bold))
     ("TODAY"          . (:foreground "pale green"      :weight bold))
     ("DONE"           . (:foreground "dim gray"        :weight bold))
     ("CANCELLED"      . (:foreground "dark gray"       :weight bold))))
  (org-use-sub-superscripts '{})


;;; Config:

  :config
  (defvar-keymap that1guycolin/org-functions-map
    :doc "Useful functions inside and outside of Org-mode."
    "o" #'org-mode
    "a" #'org-agenda
    "c" #'org-capture
    "l" #'org-store-link)
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements that1guycolin/org-functions-map
      "o" "Org Mode"
      "a" "Agenda"
      "c" "Capture"
      "l" "Store Link"))
  (require 'org-id)
  (require 'org-protocol)
  (require 'ox-texinfo)

  (advice-add #'org-id-new :around #'that1guycolin/org-dynamic-id)

  (keymap-set org-mode-map "C-c b" that1guycolin/org-insert-block-map)
  (let ((lang-mode-cells '(("bash"   . bash-ts) ("bash2" . bash-ts)
                           ("cmake"  . cmake-ts) ("json" . json-ts)
                           ("kdl"    . kdl) ("lisp" . lisp-ts) ("lua" . lua-ts)
                           ("python" . python-ts)  ("sh" . bash-ts)
                           ("toml"   . toml-ts)  ("yaml" . yaml-ts)
                           ("zsh"    . bash-ts))))
    (setq org-src-lang-modes
          (assoc-delete-all (car lang-mode-cells) org-src-lang-modes))
    (mapc (lambda (cons) (add-to-list 'org-src-lang-modes cons))
          lang-mode-cells))

  (with-eval-after-load 'ob
    (setq org-babel-default-header-args
          (cons '(:results . "value verbatim replace")
                (assq-delete-all :results org-babel-default-header-args)))
    (setq org-babel-default-header-args:zsh '((:results . "output")))
    (mapc (lambda (l) (add-to-list 'org-babel-load-languages `(,l . t)))
          '(lisp lua makefile org python shell))
    (org-babel-do-load-languages
     'org-babel-load-languages
     org-babel-load-languages))

  (with-eval-after-load 'ob-lisp
    (setq org-babel-lisp-eval-fn 'sly)))


(provide 'c-org)
;;; c-org.el ends here

                                        ; LocalWords:  ov grp i1exdt hogmannn Za
                                        ; LocalWords:  nComments nSCHEDULED
