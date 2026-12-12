;;; 03-idemacs.el --- Code Smarter, Not Harder -*- lexical-binding: t -*-

;;; Packages included:

;; adaptive-wrap, adjust-parens, apheleia, auto-rename-tag, cmake-font-lock,
;; cmake-ide, cmake-ts-mode, comment-dwim-2, conf-mode, consult-eglot,
;; consult-eglot-embark, consult-flycheck, css-mode, csv-mode,
;; dockerfile-ts-mode, docstr, dumb-jump, eask-mode, editorconfig, eglot,
;; eglot-tempel, eldoc-cmake, elisp-def, emacs-lisp-mode, eros, eros-inspector,
;; fish-mode, flycheck, flycheck-color-mode-line, flycheck-eask,
;; flycheck-eglot, flycheck-guile, flycheck-package, flycheck-posframe,
;; flycheck-relint, flyspell, flyspell-correct, flyspell-correct-avy-menu,
;; gaudy-cl, geiser, geiser-guile, glsl-mode, go-ts-mode, grip-mode, hideshow,
;; ielm, ini-mode, inspector, json-ts-mode, just-ts-mode, kdl-mode, kirigami,
;; let-completion, lisp-semantic-hl, lisp-ts-mode, live-py-mode, lsp-snippet,
;; lua-ts-mode, macrostep, macrostep-geiser, makefile-mode, markdown-ts-mode,
;; morlock, nxml-mode, outline, outline-indent, pkgbuild-mode, python-mode,
;; python-pytest, python-x, rainbow-delimiters, rtags, rust-ts-mode, rustic,
;; scheme, sh-script, shfmt, sly, sly-asdf, sly-quicklisp, smartparens,
;; suggest, systemd, text-mode, toml-ts-mode, tree-inspector, treesit,
;; treesit-fold, visual-regexp, visual-regexp-steroids, yaml-pro, yaml-ts-mode

;;; Commentary:

;; The purpose of this file is to define how Emacs should behave when actually
;; working with code. The packages at the top of the file apply to all
;; languages; later in the document, s-exps are separated into groups to
;; define packages and features unique to different languages. Ultimately, the
;; goal is to set up IDE-like features within Emacs, and thus, IDEmacs.

;;; Code:

(declare-function corfu-mode "corfu")
(declare-function embark-act "embark")
(declare-function no-littering-expand-var-file-name "no-littering")
(declare-function that1guycolin/emacs-run-for-type "init")
(declare-function that1guycolin/flycheck-vale-setup "flycheck-custom-checkers")
(declare-function that1guycolin/prepend-termux-prefix "init")
(declare-function that1guycolin/setup-untabify-save "b-emacs")
(defvar elpaca-sources-directory)
(defvar minions-prominent-modes)
(defvar that1guycolin/scripts-directory)


;;; Treesit:

(use-package treesit
  :ensure nil
  :demand t
  :preface
  (defun that1guycolin/treesit-install-language-grammars ()
    "Install all treesit grammars for all languages."
    (interactive)
    (let ((ts-dir (car treesit-extra-load-path))
          (langs (mapcar #'car treesit-language-source-alist)))
      (when (and (file-directory-p ts-dir)
                 (directory-empty-p ts-dir))
        (mapc (lambda (lang)
                (treesit-install-language-grammar lang ts-dir)) langs))))
  
  :mode ("\\.tsx\\'" . tsx-ts-mode)
  :custom
  (treesit-enabled-modes t)
  (treesit-font-lock-level 4)
  :config
  (setq
   treesit-language-source-alist
   '((bash . ("https://github.com/tree-sitter/tree-sitter-bash"))
     (commonlisp . ("https://github.com/tree-sitter-grammars/tree-sitter-commonlisp"))
     (cmake . ("https://github.com/uyha/tree-sitter-cmake"))
     (css . ("https://github.com/tree-sitter/tree-sitter-css"))
     (cpp . ("https://github.com/tree-sitter/tree-sitter-cpp"))
     (dockerfile . ("https://github.com/camdencheek/tree-sitter-dockerfile"))
     (fish . ("https://github.com/ram02z/tree-sitter-fish"))
     (elisp . ("https://github.com/Wilfred/tree-sitter-elisp"))
     (gitcommit . ("https://github.com/gbprod/tree-sitter-gitcommit"))
     (go . ("https://github.com/tree-sitter/tree-sitter-go"))
     (html . ("https://github.com/tree-sitter/tree-sitter-html"))
     (javascript . ("https://github.com/tree-sitter/tree-sitter-javascript"
                    "master" "src"))
     (json . ("https://github.com/tree-sitter/tree-sitter-json"))
     (json5 . ("https://github.com/Joakker/tree-sitter-json5"))
     (just . ("https://github.com/casey/tree-sitter-just.git"))
     (kdl . ("https://github.com/tree-sitter-grammars/tree-sitter-kdl"))
     (lua . ("https://github.com/MunifTanjim/tree-sitter-lua"))
     (make . ("https://github.com/alemuller/tree-sitter-make"))
     (markdown . ("https://github.com/tree-sitter-grammars/tree-sitter-markdown"
                  "split_parser" "tree-sitter-markdown/src"))
     (markdown-inline . ("https://github.com/tree-sitter-grammars/tree-sitter-markdown"
                         "split_parser" "tree-sitter-markdown-inline/src"))
     (powershell . ("https://github.com/airbus-cert/tree-sitter-powershell"))
     (python . ("https://github.com/tree-sitter/tree-sitter-python"))
     (rust . ("https://github.com/tree-sitter/tree-sitter-rust"))
     (scheme . ("https://github.com/6cdh/tree-sitter-scheme"))
     (toml . ("https://github.com/ikatyang/tree-sitter-toml"))
     (tsx . ("https://github.com/tree-sitter/tree-sitter-typescript"
             "master" "tsx/src"))
     (typescript . ("https://github.com/tree-sitter/tree-sitter-typescript"
                    "master" "typescript/src"))
     (xml . ("https://github.com/tree-sitter-grammars/tree-sitter-xml"))
     (yaml . ("https://github.com/ikatyang/tree-sitter-yaml"))
     (zsh . ("https://github.com/georgeharker/tree-sitter-zsh"))))
  
  (add-hook 'elpaca-after-init-hook
            (lambda ()
              (run-with-timer
               10 nil #'that1guycolin/treesit-install-language-grammars))))


;;; Text manipulation:

(use-package adaptive-wrap
  :defer t
  :hook ((conf-mode prog-mode text-mode) . adaptive-wrap-prefix-mode))

(use-package comment-dwim-2
  :defer t
  :bind ([remap comment-dwim] . comment-dwim-2))

(use-package docstr
  :defer t
  :commands (docstr-mode)
  :functions (docstr--doc-valid-p
              docstr--looking-back docstr--insert-doc-string
              docstr--generic-search-string docstr-lua--before-insert
              docstr-trigger-lua)
  :defines (docstr-go-modes
            docstr-lua-style docstr-lua-modes docstr-python-modes)
  :custom (docstr-python-style 'google))

(use-package dumb-jump
  :demand t
  :bind ("M-j" . dumb-jump-find-references)
  :functions (dumb-jump-xref-activate)
  :custom
  (dumb-jump-prefer-searcher 'ag)
  (xref-show-definitions-function #'consult-xref)
  :config (add-hook 'xref-backend-functions #'dumb-jump-xref-activate))

(use-package editorconfig
  :ensure nil
  :defer t
  :hook ((conf-mode prog-mode text-mode) . editorconfig-mode))

(use-package rainbow-delimiters
  :defer t
  :hook ((conf-mode prog-mode text-mode) . rainbow-delimiters-mode))

(use-package smartparens
  :defer t
  :hook ((conf-mode prog-mode text-mode) . smartparens-mode)
  :config (require 'smartparens-config))

(use-package visual-regexp
  :defer t
  :bind (("C-c r" . vr/replace)
         ("C-c q" . vr/query-replace)))

(use-package visual-regexp-steroids
  :defer t
  :bind (([remap isearch-forward-regexp]  . vr/isearch-forward)
         ([remap isearch-backward-regexp] . vr/isearch-backward)))


;;; Linting (flycheck):

(use-package flycheck
  :defer t
  :preface
  :hook (flycheck-mode . flycheck-annotate-mode)
  :commands (flycheck-mode)
  :functions (flycheck-add-mode
              flycheck-error-new-at flycheck-parse-json flycheck-select-checker)
  :custom
  (flycheck-disabled-checkers
   '(emacs-lisp-elsa racket rpm-rpmlint yaml-jsyaml yaml-ruby))
  (flycheck-emacs-lisp-load-path 'inherit)
  (flycheck-shellcheck-infer-shell t)
  (flycheck-sh-bash-executable "/usr/bin/bash")
  (flycheck-sh-posix-bash-executable "/usr/bin/bash")
  (flycheck-sh-posix-dash-executable "/usr/bin/dash")
  (flycheck-sh-shellcheck-executable "/usr/bin/shellcheck")
  (flycheck-sh-zsh-executable "/usr/bin/zsh")
  :config
  (require 'flycheck-custom-checkers)

  (add-to-list 'flycheck-shellcheck-supported-shells 'dash)
  (when (eq system-type 'android)
    (mapc #'that1guycolin/prepend-termux-prefix
          '(flycheck-sh-bash-executable
            flycheck-sh-posix-bash-executable
            flycheck-sh-posix-dash-executable
            flycheck-sh-shellcheck-executable
            flycheck-sh-zsh-executable)))

  (with-eval-after-load 'minions
    (add-to-list 'minions-prominent-modes 'flycheck-mode)))

(use-package flycheck-color-mode-line
  :after (flycheck)
  :defer t
  :hook (flycheck-mode . flycheck-color-mode-line-mode))

(use-package consult-flycheck
  :after (consult flycheck)
  :demand t)


;;; Formatting (apheleia):

(use-package apheleia
  :defer t
  :bind ("C-c f" . apheleia-format-buffer)
  :commands (apheleia-mode))


;;; Language-Server-Protocol (eglot):

(use-package hydra
  :demand t
  :functions (defhydra))

(use-package eglot
  :ensure nil
  :demand t
  :preface
  (defun that1guycolin/eglot-remove-mode-servers (mode)
    "Remove servers for MODE from `eglot-server-programs'."
    (setq eglot-server-programs
          (cl-remove-if
           (lambda (cell)
             (memq mode (ensure-list (car cell))))
           eglot-server-programs)))

  (defun that1guycolin/eglot--port-available-p (port)
    "Return non-nil if PORT is free to bind on localhost."
    (condition-case nil
        (let ((probe (make-network-process
                      :name "eglot-port-probe"
                      :server t
                      :host "localhost"
                      :service port
                      :noquery t)))
          (delete-process probe)
          t)
      (file-error nil)))
  :bind (:map ctl-x-map ("e" . eglot))
  :functions (eglot-clear-status
              eglot-code-action-extract eglot-code-action-inline
              eglot-code-action-organize-imports eglot-code-action-quickfix
              eglot-code-action-rewrite eglot-code-actions
              eglot-describe-connection eglot-find-declaration
              eglot-find-implementation eglot-find-typeDefinition eglot-format
              eglot-list-connections eglot-manual eglot-reconnect eglot-rename
              eglot-show-workspace-configuration eglot-shutdown
              eglot-shutdown-all)
  :config
  (with-eval-after-load 'hydra
    (defhydra that1guycolin/eglot-hydra
      (ctl-x-map "e" :color blue)
      "Common actions when running Eglot."
      ("e" eglot "activate eglot" :column "Server")
      ("r" eglot-reconnect "reconnect" :column "Server")
      ("W" eglot-show-workspace-configuration "show config" :column "Server")
      ("c" eglot-describe-connection "local connection" :column "Server")
      ("C" eglot-list-connections "all connections" :column "Server")
      ("s" eglot-shutdown "shutdown" :column "Server")
      ("S" eglot-shutdown-all "shutdown all" :column "Server")
      ("a" eglot-code-actions "submenu" :column "Actions")
      ("x" eglot-code-action-extract "extract" :column "Actions")
      ("l" eglot-code-action-inline "inline" :column "Actions")
      ("o" eglot-code-action-organize-imports "organize imports"
       :column "Actions")
      ("k" eglot-code-action-quickfix "quickfix" :column "Actions")
      ("w" eglot-code-action-rewrite "rewrite" :column "Actions")
      ("f" eglot-format "format" :column "Actions")
      ("y" consult-eglot-symbols "symbols" :column "Edit")
      ("d" eglot-find-declaration "find declaration" :column "Edit")
      ("i" eglot-find-implementation "find implementation" :column "Edit")
      ("t" eglot-find-typeDefinition "find typeDef" :column "Edit")
      ("n" eglot-rename "rename symbol" :column "Edit")
      ("m" eglot-manual "manual" :column "Edit")
      ("X" eglot-clear-status "clear status" :column "Edit")
      ("q" nil "quit" :column "Edit"))
    (keymap-set ctl-x-map "e" 'that1guycolin/eglot-hydra/body)))

(use-package consult-eglot
  :after (consult eglot)
  :demand t
  :commands (consult-eglot-symbols))

(use-package consult-eglot-embark
  :after (consult-eglot embark)
  :defer t
  :hook (eglot-managed-mode . consult-eglot-embark-mode))

(use-package flycheck-eglot
  :after (eglot)
  :defer t
  :hook (eglot-managed-mode . flycheck-eglot-mode))

(use-package lsp-snippet
  :ensure (lsp-snippet
           :id lsp-snippet :type git :host github
           :depth treeless :protocol https :autoloads t
           :repo "svaante/lsp-snippet" :main "lsp-snippet.el"
           :build t :files ("Makefile" "*.el") :autoloads t)
  :after (eglot tempel)
  :demand t
  :config
  (require 'lsp-snippet-tempel)
  (lsp-snippet-tempel-eglot-init))

(use-package eglot-tempel
  :after (eglot tempel)
  :defer t
  :hook (eglot-managed-mode . eglot-tempel-mode))


;;; Code Folding:

;; Based on buffer-syntax
(use-package hideshow
  :ensure nil
  :defer t
  :commands (hs-minor-mode))

;; Based on headings
(use-package outline
  :ensure nil
  :defer t
  :commands (outline-minor-mode))

;; Based on indentation
(use-package outline-indent
  :defer t
  :commands (outline-indent-minor-mode)
  :custom (outline-indent-ellipsis " …"))

;; Based on treesit language syntax
(use-package treesit-fold
  :defer t
  :commands (treesit-fold-mode)
  :custom
  (treesit-fold-line-count-show t)
  (treesit-fold-line-count-format " …")
  :config (set-face-attribute 'treesit-fold-replacement-face nil
                              :foreground "#808080"
                              :box nil
                              :weight 'bold))

;; Allows use of same keybindings across backends
(use-package kirigami
  :defer t
  :preface
  (defvar-keymap that1guycolin/kirigami-functions-map
    :doc "Common code folding functions from `kirigami'."
    "o" #'kirigami-open-fold
    "r" #'kirigami-open-fold-rec
    "u" #'kirigami-open-folds
    "c" #'kirigami-close-fold
    "f" #'kirigami-close-folds
    "a" #'kirigami-toggle-fold)
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements
      that1guycolin/kirigami-functions-map
      "o" "Open Fold"
      "r" "Recursively Open Fold"
      "u" "Open Folds"
      "c" "Close Fold"
      "f" "Close Folds"
      "a" "Toggle Folds"))
  :bind-keymap ("C-c z" . that1guycolin/kirigami-functions-map)
  :functions (kirigami-open-fold
              kirigami-open-fold-rec kirigami-open-folds kirigami-close-fold
              kirigami-close-folds kirigami-toggle-fold)
  :commands (kirigami-mode))


;;; Spellcheck:

(use-package flyspell
  :ensure nil
  :defer t
  :hook ((prog-mode conf-mode text-mode) . flyspell-mode)
  :custom
  (ispell-program-name "hunspell")
  (ispell-dictionary "en_US")
  :config
  (keymap-unset flyspell-mode-map "C-.")
  (keymap-global-set "C-." #'embark-act))

(use-package flyspell-correct
  :after (flyspell)
  :demand t
  :bind (:map flyspell-mode-map ("C-&" . flyspell-correct-wrapper)))

(use-package flyspell-correct-avy-menu
  :after (flyspell-correct avy)
  :demand t)


;;; (E)Lisp:

;; Base packages
(use-package elisp-mode
  :ensure nil
  :defer t
  :hook ((emacs-lisp-mode . apheleia-mode)
         (emacs-lisp-mode . flycheck-mode)
         (emacs-lisp-mode . outline-minor-mode)
         (emacs-lisp-mode . kirigami-mode)
         (emacs-lisp-mode . that1guycolin/setup-untabify-save)
         (emacs-lisp-mode . (lambda () (setq-local fill-column 80))))
  :mode ("\\.el\\'" . emacs-lisp-mode))

(use-package lisp-ts-mode
  :defer t
  :preface
  (defcustom that1guycolin/eglot-lisp-alive-port 8006
    "Port used to connect to the alive-lsp Common Lisp language server."
    :type 'integer
    :group 'eglot)
  
  :hook ((lisp-ts-mode . apheleia-mode)
         (lisp-ts-mode . flycheck-mode)
         (lisp-ts-mode . treesit-fold-mode)
         (lisp-ts-mode . kirigami-mode)
         (lisp-ts-mode . that1guycolin/setup-untabify-save)
         (lisp-ts-mode . (lambda () (setq-local fill-column 80))))
  :interpreter "sbcl"
  :mode ("\\.lisp\\'" "\\.cl\\'" "\\.asd\\'")
  :init
  (add-to-list 'major-mode-remap-alist '(lisp-mode . lisp-ts-mode))
  :config
  (setf (alist-get 'lisp-ts-mode font-lock-ignore)
        lisp-ts-mode-font-lock-ignore-keywords)

  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'lisp-mode)
    (add-to-list
     'eglot-server-programs
     '((lisp-mode lisp-ts-mode) .
       (lambda (_interactive _project)
         (unless (that1guycolin/eglot--port-available-p
                  that1guycolin/eglot-lisp-alive-port)
           (error "Port %d is already in use"
                  that1guycolin/eglot-lisp-alive-port))
         (make-process
          :name "alive-lsp"
          :buffer (get-buffer-create "*alive-lsp*")
          :noquery t
          :sentinel #'ignore
          :filter #'ignore
          :command (list "sbcl"
                         "--eval" "(require :asdf)"
                         "--eval" "(asdf:load-system :alive-lsp)"
                         "--eval"
                         (format "(alive/server::start :port %d)"
                                 that1guycolin/eglot-lisp-alive-port)))
         (sleep-for 1)
         (list "localhost" that1guycolin/eglot-lisp-alive-port))))))

(use-package scheme-ts-mode
  :ensure (scheme-ts-mode :host codeberg :repo "dieggsy/scheme-ts-mode")
  :defer t
  :hook ((scheme-ts-mode . apheleia-mode)
         (scheme-ts-mode . flycheck-mode)
         (scheme-ts-mode . outline-minor-mode)
         (scheme-ts-mode . kirigami-mode)
         (scheme-ts-mode . that1guycolin/setup-untabify-save)
         (scheme-ts-mode . (lambda () (setq-local fill-column 80))))
  :mode ("\\.scm\\'" . scheme-ts-mode)
  :init (add-to-list 'major-mode-remap-alist '(scheme-mode . scheme-ts-mode))
  :config
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '((scheme-ts-mode) . ("guile-lsp-server"))))
  (with-eval-after-load 'apheleia
    (setf (alist-get 'scheme-ts-mode apheleia-mode-alist) 'lisp-indent)))

(use-package adjust-parens
  :defer t
  :hook ((emacs-lisp-mode lisp-ts-mode scheme-ts-mode) . adjust-parens-mode))

(use-package eask-mode
  :defer t
  :hook ((eask-mode . apheleia-mode)
         (eask-mode . flycheck-mode))
  :mode "Eask\\'"
  :config (with-eval-after-load 'apheleia
            (setf (alist-get 'eask-mode apheleia-mode-alist) 'lisp-indent)))

(use-package elisp-def
  :defer t
  :hook (emacs-lisp-mode . elisp-def-mode))

(use-package eros
  :defer t
  :hook (emacs-lisp-mode . eros-mode))

(use-package flycheck-eask
  :after (flycheck eask-mode)
  :demand t
  :functions (flycheck-eask-setup)
  :config (flycheck-eask-setup))

(use-package flycheck-guile
  :demand t
  :hook ((geiser-mode scheme-ts-mode) . (lambda ()
                                          (flycheck-select-checker 'guile)) ))

(use-package flycheck-package
  :after (flycheck elisp-mode)
  :demand t
  :functions (flycheck-package-setup)
  :config (flycheck-package-setup))

(use-package flycheck-relint
  :after (flycheck elisp-mode)
  :demand t
  :functions (flycheck-relint-setup)
  :config (flycheck-relint-setup))

(use-package gaudy-cl
  :ensure (gaudy-cl :host codeberg :repo "zshaftel/gaudy-cl"
                    :files (:defaults "*.lisp" "*.asd"))
  :defer t
  :hook (lisp-ts-mode . gaudy-cl-mode)
  :custom (gaudy-cl-backend 'sly)
  :config
  (setf (alist-get 'gaudy-cl-mode font-lock-ignore)
        gaudy-cl-font-lock-ignore-keywords)
  (add-hook 'gaudy-cl-mode-hook #'gaudy-cl-highlight-mode))

(use-package geiser
  :defer t
  :hook ((scheme-ts-mode . turn-on-geiser-mode)
         (geiser-repl-mode . (lambda () (setq-local fill-column 1000))))
  :defines (geiser-mode-map)
  :custom (geiser-repl-use-other-window t))

(use-package geiser-guile
  :after (geiser)
  :demand t
  :bind ("C-c C-M-s" . geiser-guile-switch))

(use-package ielm
  :ensure nil
  :defer t
  :bind ("C-c I" . ielm))

(use-package inspector
  :defer t
  :bind (:map emacs-lisp-mode-map ("M-I e" . inspector-inspect-expression))
  :custom (inspector-switch-to-buffer nil))

(use-package eros-inspector
  :after (eros inspector)
  :demand t
  :bind (:map emacs-lisp-mode-map
              ([remap eros-eval-last-sexp] . eros-inspector-eval-last-sexp)
              ([remap eros-eval-defun]     . eros-inspector-eval-defun)))

(use-package let-completion
  :defer t
  :hook (emacs-lisp-mode . let-completion-mode))

(use-package lisp-semantic-hl
  :defer t
  :hook ((emacs-lisp-mode lisp-ts-mode) . lisp-semantic-hl-mode))

(use-package macrostep
  :defer t
  :bind (:map emacs-lisp-mode-map
              ("C-c C-m" . macrostep-expand)))

(use-package macrostep-geiser
  :defer t
  :bind ((:map geiser-mode-map
               ("C-c j" . macrostep-geiser))
         (:map geiser-repl-mode-map
               ("C-c j" . macrostep-geiser)))
  :functions (macrostep-geiser-setup)
  :config (macrostep-geiser-setup))

(use-package morlock
  :defer t
  :hook (emacs-lisp-mode . morlock-mode))

(use-package suggest
  :defer t
  :bind (:map emacs-lisp-mode-map
              ("C-c S" . suggest)))

(use-package tree-inspector
  :defer t
  :bind (:map emacs-lisp-mode-map
              ("M-I t" . tree-inspector-inspect-expression)
              ("M-I s" . tree-inspector-inspect-last-sexp)))

(use-package sly
  :defer t
  :preface
  (defun that1guycolin/sly-autoconnect ()
    "Start sly based on `system-type'.

In the Android GUI app, connect to a running slynk instance at
localhost:4005. Otherwise, invoke command `sly'."
    (interactive)
    (that1guycolin/emacs-run-for-type
     #'sly #'sly #'sly-connect :gui-args '("localhost" 4005)))

  (defun that1guycolin/sly-load-if-not-connected ()
    "Connect to sly, unless an active connection exists already."
    (unless (sly-connected-p)
      (save-excursion (that1guycolin/sly-autoconnect))))

  :bind ("C-c l" . that1guycolin/sly-autoconnect)
  :hook ((lisp-ts-mode . sly-editing-mode)
         (sly-mrepl-mode . corfu-mode)
         (sly-mrepl-mode . (lambda () (setq-local fill-column 1000)))
         (sly-mode . that1guycolin/sly-load-if-not-connected))
  :functions (sly
              sly-apropos sly-cd sly-connect sly-connected-p
              sly-describe-symbol sly-disconnect sly-disconnect-all
              sly-inspect sly-mrepl sly-mrepl-new sly-mrepl-set-directory
              sly-mrepl-sync)
  :init
  (setq inferior-lisp-program "sbcl")
  (mapc (lambda (c)
          (add-to-list 'sly-contribs c))
        '(sly-fancy sly-mrepl sly-indentation sly-package-fu))
  :custom
  (sly-auto-start 'always)
  (sly-lisp-implementations
   `((sbcl ("lisp-repl-core-dumper" "sbcl"))))
  :config
  (keymap-unset sly-editing-mode-map "M-p")

  (with-eval-after-load 'hydra
    (defhydra that1guycolin/slydra
      (:color blue)
      "Common functions for Sly."
      ("s" that1guycolin/sly-autoconnect "Sly" :column "Connection")
      ("c" sly-connect "Sly Connect" :column "Connection")
      ("d" sly-disconnect "Sly Disconnect" :column "Connection")
      ("D" sly-disconnect-all "Sly Disconnect (All)" :column "Connection")
      ("r" sly-mrepl "Open" :column "REPL")
      ("m" sly-mrepl-set-directory "Set Directory" :column "REPL" :exit nil)
      ("n" sly-mrepl-new "New" :column "REPL")
      ("s" sly-mrepl-sync "Sync" :column "REPL" :exit nil)
      ("h" sly-cd "Change Directory" :column "Utilities" :exit nil)
      ("i" sly-inspect "Inspect" :column "Utilities")
      ("a" sly-apropos "Match Symbol" :column "Utilities")
      ("w" sly-describe-symbol "Describe Symbol" :column "Utilities")
      ("q" nil "quit" :column "Utilities"))
    (keymap-global-set "C-c l" 'that1guycolin/slydra/body)))

(use-package sly-quicklisp
  :after (sly)
  :demand t)

(use-package sly-asdf
  :after (sly)
  :demand t
  :init (add-to-list 'sly-contribs 'sly-asdf 'append))


;;; Other Programming Languages:

;; CSS:
(use-package css-mode
  :ensure nil
  :defer t
  :hook ((css-ts-mode . apheleia-mode)
         (css-ts-mode . flycheck-mode)
         (css-ts-mode . treesit-fold-mode)
         (css-ts-mode . kirigami-mode)
         (css-ts-mode . (lambda () (setq-local fill-column 80))))
  :mode "\\.css\\'"
  :init (add-to-list 'major-mode-remap-alist '(css-mode . css-ts-mode)))


;; CSV:
(use-package csv-mode
  :defer t
  :hook (csv-mode . (lambda () (setq-local fill-column 1000)))
  :mode "\\.csv\\'"
  :config
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'css-mode)
    (add-to-list 'eglot-server-programs
                 '((css-ts-mode) . ("vscode-css-language-server" "--stdio")))))


;; Containers:
(use-package dockerfile-ts-mode
  :ensure nil
  :defer t
  :hook ((dockerfile-ts-mode . apheleia-mode)
         (dockerfile-ts-mode . flycheck-mode)
         (dockerfile-ts-mode . treesit-fold-mode)
         (dockerfile-ts-mode . kirigami-mode)
         (dockerfile-ts-mode . (lambda () (setq-local fill-column 100))))
  :mode ("Dockerfile\\'" "Containerfile\\'")
  :config
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'dockerfile-mode)
    (add-to-list 'eglot-server-programs
                 '((dockerfile-ts-mode) .
                   ("docker-language-server" "start" "--stdio")))))


;; Shaders:
(use-package glsl-mode
  :defer t
  :hook (glsl-mode . (lambda () (setq-local fill-column 100)))
  :mode "\\.glsl\\'")


;; Go:
(use-package go-ts-mode
  :ensure nil
  :defer t
  :hook ((go-ts-mode . apheleia-mode)
         (go-ts-mode . docstr-mode)
         (go-ts-mode . flycheck-mode)
         (go-ts-mode . treesit-fold-mode)
         (go-ts-mode . kirigami-mode)
         (go-ts-mode . (lambda () (setq-local fill-column 80))))
  :mode "\\.go\\'"
  :config (with-eval-after-load 'docstr
            (add-to-list 'docstr-writers-alist
                         '(go-ts-mode . docstr-writers-golang))
            (add-to-list 'docstr-go-modes 'go-ts-mode)))


;; Lua:
(use-package lua-ts-mode
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/docstr-trigger-lua (&rest _)
    "Trigger `docstr' for Lua's \\='---' documentation marker."
    (when (and (memq major-mode '(lua-mode lua-ts-mode))
               (docstr--doc-valid-p)
               (docstr--looking-back "---" 3)
               (memq docstr-lua-style '(luadoc doxygen)))
      (add-hook 'docstr-before-insert-hook #'docstr-lua--before-insert nil t)
      (docstr--insert-doc-string (docstr--generic-search-string 1 ")"))))
  
  :hook ((lua-ts-mode . apheleia-mode)
         (lua-ts-mode . docstr-mode)
         (lua-ts-mode . flycheck-mode)
         (lua-ts-mode . treesit-fold-mode)
         (lua-ts-mode . kirigami-mode)
         (lua-ts-mode . (lambda () (setq-local fill-column 120))))
  :mode "\\.lua\\'"
  :init (add-to-list 'major-mode-remap-alist '(lua-mode . lua-ts-mode))
  :custom (lua-ts-inferior-lua "luajit")
  :config
  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'stylua apheleia-formatters)
     '("stylua" "--search-parent-directories" "--stdin-filepath" filepath "-")))

  (with-eval-after-load 'docstr
    (add-to-list 'docstr-writers-alist
                 '(lua-ts-mode . docstr-writers-lua))
    (setq docstr-trigger-alist
          (cons '("-" . that1guycolin/docstr-trigger-lua)
                (cl-remove-if (lambda (trigger)
                                (eq (cdr trigger) #'docstr-trigger-lua))
                              docstr-trigger-alist)))
    (with-eval-after-load 'docstr-lua
      (add-to-list 'docstr-lua-modes 'lua-ts-mode))
    (with-eval-after-load 'docstr-key
      (add-to-list 'docstr-key-javadoc-like-modes 'lua-ts-mode)))
  
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'lua-mode)
    (add-to-list 'eglot-server-programs
                 '((lua-mode lua-ts-mode) . ("emmylua_ls")))))


;; Markdown:
(use-package markdown-ts-mode
  :ensure nil
  :defer t
  :hook ((markdown-ts-mode . apheleia-mode)
         (markdown-ts-mode . flycheck-mode)
         (markdown-ts-mode . treesit-fold-mode)
         (markdown-ts-mode . kirigami-mode)
         (markdown-ts-mode . (lambda () (setq-local fill-column 80))))
  :mode ("\\.md\\'" "README\\'" "INSTALL\\'")
  :init (add-to-list 'major-mode-remap-alist
                     '(markdown-mode . markdown-ts-mode))
  :config
  (keymap-set markdown-ts-mode-map "C-c C-x" #'toggle-frame-maximized)

  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'markdown-mode    apheleia-mode-alist) 'rumdl
     (alist-get 'markdown-ts-mode apheleia-mode-alist) 'rumdl
     (alist-get 'gfm-mode         apheleia-mode-alist) 'rumdl))
  
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'markdown-mode)
    (add-to-list 'eglot-server-programs
                 '((markdown-mode markdown-ts-mode) . ("rumdl" "server")))))

(use-package grip-mode
  :defer t
  :bind (:map markdown-ts-mode-map
              ("C-c g" . grip-mode))
  :custom (grip-command 'auto))


;; Python:
(use-package python-mode
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/python-uv-script-p ()
    "Return non-nil if current buffer is a uv script."
    (and buffer-file-name
         (save-excursion
           (goto-char (point-min))
           (or (looking-at-p
                (rx "#!/usr/bin/env -S uv run --script"))
               (looking-at-p
                (rx "# /// script"))))))

  (defun that1guycolin/python-run-smart ()
    "Run current Python file appropriately."
    (interactive)
    (cond
     ((that1guycolin/python-uv-script-p)
      (compile
       (format "uv run %s"
               (shell-quote-argument buffer-file-name))))
     ((locate-dominating-file default-directory "pyproject.toml")
      (compile "uv run python -m pytest"))
     (t
      (compile
       (format "python %s"
               (shell-quote-argument buffer-file-name))))))

  :bind (:map python-base-mode-map
              ("C-c C-k c" . python-skeleton-class)
              ("C-c C-k d" . python-skeleton-def)
              ("C-c C-k f" . python-skeleton-for)
              ("C-c C-k i" . python-skeleton-if)
              ("C-c C-k m" . python-skeleton-import)
              ("C-c C-k t" . python-skeleton-try)
              ("C-c C-k w" . python-skeleton-while)
              ("C-c C-r"   . that1guycolin/python-run-smart))
  :hook ((python-ts-mode . apheleia-mode)
         (python-ts-mode . docstr-mode)
         (python-ts-mode . flycheck-mode)
         (python-ts-mode . outline-indent-minor-mode)
         (python-ts-mode . kirigami-mode)
         (python-ts-mode . that1guycolin/setup-untabify-save)
         (python-ts-mode . (lambda () (setq-local fill-column 88))))
  :interpreter ("python3" "uv")
  :mode "\\.py\\'"
  :functions (python-skeleton-class
              python-skeleton-def python-skeleton-for python-skeleton-if
              python-skeleton-import python-skeleton-try python-skeleton-while)
  :defines (python-base-mode-map)
  :init (add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode))
  :custom
  (python-indent-offset 4)
  (python-shell-interpreter "python3")
  :config
  (keymap-unset python-base-mode-map "C-c C-t")

  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'ruff apheleia-formatters) '("ruff" "format" "-")
     (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff))

  (with-eval-after-load 'docstr
    (add-to-list 'docstr-writers-alist
                 '(python-ts-mode . docstr-writers-python))
    (with-eval-after-load 'docstr-python
      (add-to-list 'docstr-python-modes 'python-ts-mode))
    (with-eval-after-load 'docstr-key
      (add-to-list 'docstr-key-sharp-doc-modes 'python-ts-mode)))
  
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'python-mode)
    (add-to-list 'eglot-server-programs
                 '((python-ts-mode) . ("uv" "run" "rass" "python")))))

(use-package live-py-mode
  :after (python-ts-mode)
  :defer t
  :bind (:map python-base-mode-map
              ("C-c L" . live-py-mode)))

(use-package python-pytest
  :after (python-ts-mode)
  :defer t
  :bind (:map python-base-mode-map
              ("C-c C-t" . python-pytest-dispatch)))

(use-package python-x
  :after (python-ts-mode)
  :demand t
  :functions (python-x-setup)
  :config (python-x-setup))


;; Rust/Cargo:
(use-package rust-ts-mode
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/rust--hook-function ()
    "Setup workspace for editing rust."
    (docstr-mode -1)
    (apheleia-mode 1) (flycheck-mode 1)
    (treesit-fold-mode) (kirigami-mode)
    (setq-local fill-column 100))
  :hook ((rust-ts-mode . apheleia-mode)
         (rust-ts-mode . eglot-mode)
         (rust-ts-mode . flycheck-mode)
         (rust-ts-mode . treesit-fold-mode)
         (rust-ts-mode . kirigami-mode)
         (rust-ts-mode . (lambda () (setq-local fill-column 100))))
  :mode "\\.rs\\'"
  :init (add-to-list 'major-mode-remap-alist '(rust-mode . rust-ts-mode)))

(use-package rustic
  :defer t
  :hook (rust-ts-mode . rustic-mode)
  :custom
  (compilation-ask-about-save t)
  (rustic-analyzer-command '("/usr/lib/rustup/bin/rust-analyzer"))
  (rustic-cargo-use-last-stored-arguments t)
  (rustic-format-on-save-method 'rustic-format-buffer)
  (rustic-format-trigger 'on-save)
  (rustic-lsp-client 'eglot))


;; Shell scripts:
(use-package sh-script
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/sh-set-checker-per-shell ()
    "Select a flycheck checker based on buffer's `sh-shell'."
    (with-eval-after-load 'flycheck
      (when (eq major-mode 'sh-mode)
        (if (eq sh-shell 'zsh)
            (flycheck-select-checker 'zsh-lint)
          (flycheck-select-checker 'sh-shellcheck)))))

  :hook ((sh-mode . flycheck-mode)
         (sh-mode . hs-minor-mode)
         (sh-mode . kirigami-mode)
         (sh-mode . that1guycolin/setup-untabify-save)
         (sh-mode . (lambda () (setq-local fill-column 80)))
         (bash-ts-mode . flycheck-mode)
         (bash-ts-mode . treesit-fold-mode)
         (bash-ts-mode . kirigami-mode)
         (bash-ts-mode . that1guycolin/setup-untabify-save)
         (bash-ts-mode . (lambda () (setq-local fill-column 80)))
         (sh-set-shell . that1guycolin/sh-set-checker-per-shell))
  :mode (("\\.bash\\'" . bash-ts-mode)
         (("\\.dash\\'" "\\.sh\\'" "\\.zsh\\'") . sh-mode))
  :defines (bash-ts-mode-map sh-mode-map))


(use-package shfmt
  :defer t
  :preface
  :bind ((:map bash-ts-mode-map ("C-c f" . shfmt-buffer))
         (:map sh-mode-map      ("C-c f" . shfmt-buffer)))
  :hook ((bash-ts-mode sh-mode) . shfmt-on-save-mode)
  :custom
  (shfmt-command "shfmt")
  (shfmt-arguments '("-i" "4" "-ci")))

(use-package pkgbuild-mode
  :defer t
  :preface
  (defun that1guycolin/pkgbuild--setup-shellcheck ()
    "Modify \\='shellcheck' settings for editing PKGBUILD files.
Ensures the shell is `bash', and the recommended warnings are excluded."
    (flymake-mode -1)
    (flycheck-mode)
    (setq-local
     flycheck-shellcheck-infer-shell nil
     flycheck-shellcheck-args '("--shell=bash")
     flycheck-shellcheck-excluded-warnings '("SC2034" "SC2154" "SC2164")))

  (defun that1guycolin/pkgbuild--setup-formatter ()
    "Apply custom formatting settings for PKGBUILD files.
Effectively disable max-line-length, and set indent to 2 spaces."
    (setq-local
     shfmt-arguments '("--language-dialect=bash" "--indent=2")
     fill-column 1000))

  (defun that1guycolin/pkgbuild--extract-srcinfo-on-save ()
    "Add a local after-save hook to extract a \\='.SRCINFO' file."
    (unless (string= (file-name-base (buffer-file-name)) "PKGBUILD")
      (error "Not a PKGBUILD buffer"))
    (add-hook 'after-save-hook #'pkgbuild-update-srcinfo nil t))
  
  :hook ((pkgbuild-mode . shfmt-on-save-mode)
         (pkgbuild-mode . that1guycolin/pkgbuild--setup-shellcheck)
         (pkgbuild-mode . that1guycolin/pkgbuild--setup-formatter)
         (pkgbuild-mode . that1guycolin/pkgbuild--extract-srcinfo-on-save))
  :mode "^PKGBUILD\\'"
  :functions (pkgbuild-update-srcinfo)
  :custom
  (pkgbuild-initialize nil)
  (pkgbuild-template-default-license-identifier "GPL-3.0-only")
  (pkgbuild-update-sums-on-save nil)
  :config
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '((pkgbuild-mode) . ("termux-language-server"))))
  (with-eval-after-load 'flycheck
    (flycheck-add-mode 'sh-shellcheck 'pkgbuild-mode)))

(use-package fish-mode
  :defer t
  :hook ((fish-mode . apheleia-mode)
         (fish-mode . flycheck-mode)
         (fish-mode . (lambda () (setq-local fill-column 80))))
  :interpreter "fish"
  :mode "\\.fish\\'"
  :custom (fish-enable-auto-indent t)
  :config
  (with-eval-after-load 'apheleia
    (setf (alist-get 'fish-mode apheleia-mode-alist) 'fish-indent))
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs '((fish-mode) . ("fish-lsp" "start")))))


;; Text:
(use-package text-mode
  :ensure nil
  :defer t
  :hook ((text-mode . flycheck-mode)
         (text-mode . (lambda () (setq-local fill-column 1000))))
  :mode "\\.txt\\'"
  :config  (with-eval-after-load 'flycheck-custom-checkers
             (let ((vale-install (expand-file-name "site-lisp/.vale-styles"
                                                   user-emacs-directory)))
               (unless (file-exists-p vale-install)
                 (that1guycolin/flycheck-vale-setup)))))


;;; Build File Modes:

;;  CMake:
(use-package cmake-ts-mode
  :ensure nil
  :defer t
  :hook ((cmake-ts-mode . apheleia-mode)
         (cmake-ts-mode . treesit-fold-mode)
         (cmake-ts-mode . kirigami-mode)
         (cmake-ts-mode . (lambda () (setq-local fill-column 100))))
  :mode ("\\.cmake\\'" "CMakeLists\\.txt\\'")
  :init (add-to-list 'major-mode-remap-alist '(cmake-mode . cmake-ts-mode))
  :config
  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'neocmakelsp apheleia-formatters)
     '("neocmakelsp" "format" "--inplace" buffer-file-name)
     (alist-get 'cmake-ts-mode apheleia-mode-alist) 'neocmakelsp))

  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'cmake-mode)
    (add-to-list 'eglot-server-programs
                 '((cmake-ts-mode) . ("neocmakelsp" "stdio")))))

(use-package cmake-font-lock
  :defer t
  :hook (cmake-ts-mode . cmake-font-lock-activate)
  :defines (cmake-font-lock-modes)
  :init (setq cmake-font-lock-modes nil))

(use-package rtags
  :after (cmake-ts-mode)
  :demand t)

(use-package cmake-ide
  :after (cmake-ts-mode flycheck rtags)
  :demand t
  :functions (cmake-ide-setup)
  :config
  (cmake-ide-setup)
  (flycheck-mode 1)
  (add-hook 'cmake-ts-mode-hook #'flycheck-mode))

(use-package eldoc-cmake
  :after (cmake-ts-mode)
  :demand t
  :hook (cmake-ts-mode . eldoc-mode)
  :functions (eldoc-cmake-enable)
  :config (eldoc-cmake-enable))


;; Justfile:
(use-package just-ts-mode
  :defer t
  :hook ((just-ts-mode . treesit-fold-mode)
         (just-ts-mode . kirigami-mode)
         (just-ts-mode . (lambda () (setq-local fill-column 100))))
  :mode "justfile\\'")


;; Makefile:
(use-package makefile-mode
  :ensure nil
  :defer t
  :hook ((makefile-mode . flycheck-mode)
         (makefile-mode . (lambda () (setq-local fill-column 100))))
  :mode "Makefile\\'")


;;; Config File Modes:

;; Caddyfile:
(use-package caddyfile-mode
  :defer t
  :mode ("Caddyfile\\'" "caddy\\.conf\\'"))

;; Conf:
(use-package conf-mode
  :ensure nil
  :defer t
  :hook (conf-mode . (lambda () (setq-local fill-column 1000)))
  :mode ("\\.container" "\\.network \\'" "\\.socket\\'" "\\.timer\\'"))


;; INI:
(use-package ini-mode
  :defer t
  :hook (ini-mode . (lambda () (setq-local fill-column 1000)))
  :mode ("\\.ini\\'" "\\.desktop\\'" "\\.hook\\'"))


;; JSON:
(use-package json-ts-mode
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/apheleia-set-json-formatter (fmtr)
    "Get user-input on which FMTR they want for JSON files."
    (interactive
     (list (intern (completing-read
                    "Which formatter do you want to use for JSON files? "
                    '("jq" "prettier-json") nil t))))
    (unless (memq fmtr '(jq prettier-json))
      (user-error "Formatter must be either jq or prettier-json"))
    (setf
     (alist-get 'js-json-mode apheleia-mode-alist) fmtr
     (alist-get 'json-ts-mode apheleia-mode-alist) fmtr)
    (message "JSON formatter set to %s" fmtr))
  
  (defun that1guycolin/apheleia-toggle-json-formatter ()
    "Switch aphelia formatter between jq & prettier in json-modes."
    (interactive)
    (unless (memq major-mode '(json-ts-mode js-json-mode))
      (error "Buffer not in a json major-mode"))
    (let ((current-fmtr (alist-get major-mode apheleia-mode-alist)))
      (cond
       ((eq current-fmtr 'jq)
        (that1guycolin/apheleia-set-json-formatter 'prettier-json))
       ((eq current-fmtr 'prettier-json)
        (that1guycolin/apheleia-set-json-formatter 'jq))
       (t
        (call-interactively #'that1guycolin/apheleia-set-json-formatter)))))

  :hook ((json-ts-mode . apheleia-mode)
         (json-ts-mode . flycheck-mode)
         (json-ts-mode . treesit-fold-mode)
         (json-ts-mode . kirigami-mode)
         (json-ts-mode . (lambda () (setq-local fill-column 80))))
  :mode ("\\.json\\'" "\\.jsonc\\'")
  :config
  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'jq apheleia-formatters) '("jq" "." "-M" "--indent" "2")
     (alist-get 'json-ts-mode apheleia-mode-alist) 'jq)
    (keymap-set json-ts-mode-map "C-c v"
                #'that1guycolin/apheleia-toggle-json-formatter))

  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'json-mode)
    (add-to-list 'eglot-server-programs
                 '((js-json-mode json-ts-mode) .
                   ("vscode-json-language-server" "--stdio")))))


;; KDL:
(use-package kdl-mode
  :defer t
  :hook (kdl-mode . (lambda () (setq-local fill-column 100)))
  :mode "\\.kdl\\'")


;; Systemd:
(use-package systemd
  :defer t
  :hook ((systemd-mode . flycheck-mode)
         (systemd-mode . (lambda () (setq-local fill-column 1000))))
  :mode ("\\.service\\'"  . systemd-mode))


;; TOML:
(use-package toml-ts-mode
  :ensure nil
  :defer t
  :hook ((toml-ts-mode . apheleia-mode)
         (toml-ts-mode . treesit-fold-mode)
         (toml-ts-mode . kirigami-mode)
         (toml-ts-mode . (lambda () (setq-local fill-column 1000))))
  :mode "\\.toml\\'"
  :init (add-to-list 'major-mode-remap-alist '(conf-toml-mode . toml-ts-mode))
  :config
  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'tombi apheleia-formatters) '("tombi" "fmt" "-")
     (alist-get 'toml-ts-mode apheleia-mode-alist) 'tombi)))


;; XML:
(use-package nxml-mode
  :ensure nil
  :defer t
  :hook ((nxml-mode . apheleia-mode)
         (nxml-mode . flycheck-mode)
         (nxml-mode . hs-minor-mode)
         (nxml-mode . kirigami-mode)
         (nxml-mode . (lambda () (setq-local fill-column 1000))))
  :mode ("\\.xml\\'"
         "\\.xsd\\'" "\\.xslt\\'" "\\.svg\\'" "\\.rss\\'" "\\.pom\\'")
  :custom
  (nxml-child-indent 2)
  (nxml-attribute-indent 2)
  (nxml-slash-auto-complete-flag t)
  :config
  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'nxml-mode)
    (add-to-list 'eglot-server-programs '((nxml-mode) . ("lemminx")))))

(use-package auto-rename-tag
  :defer t
  :hook (nxml-mode . auto-rename-tag-mode))


;; YAML:
(use-package yaml-ts-mode
  :ensure nil
  :defer t
  :preface
  (defun that1guycolin/flycheck-yaml-checker ()
    "Select the linter for \\='.ya(m)l' files.
If the current `buffer-file-name' is \\='compose.ya(m)l' or
\\='docker-compose.ya(m)l', use \"dclint\". Otherwise, use \"yamllint\"."
    (unless (eq major-mode 'yaml-ts-mode)
      (error "Buffer not in yaml-ts-mode"))
    (if (and (buffer-file-name)
             (string-match-p
              "/\\(?:compose\\|docker-compose\\)\\.yam?l\\'"
              (buffer-file-name)))
        (flycheck-select-checker 'yaml-dclint)
      (flycheck-select-checker 'yaml-yamllint)))

  (defun that1guycolin/apheleia-set-yaml-formatter (fmtr)
    "Get user-input on which FMTR they want for Yaml files."
    (interactive
     (list (intern (completing-read
                    "Which formatter do you want to use for Yaml files? "
                    '("yamlfmt" "prettier-yaml") nil t))))
    (unless (memq fmtr '(yamlfmt prettier-yaml))
      (user-error "Formatter must be either yamlfmt or prettier-yaml"))
    (setf
     (alist-get 'yaml-ts-mode apheleia-mode-alist) fmtr)
    (message "Yaml formatter set to %s" fmtr))

  (defun that1guycolin/apheleia-toggle-yaml-formatter ()
    "Switch aphelia formatter between yamlfmt & prettier in yaml modes."
    (interactive)
    (unless (eq major-mode 'yaml-ts-mode)
      (error "Buffer not in a Yaml major-mode"))
    (let ((current-fmtr (alist-get major-mode apheleia-mode-alist)))
      (cond
       ((eq current-fmtr 'yamlfmt)
        (that1guycolin/apheleia-set-yaml-formatter 'prettier-yaml))
       ((eq current-fmtr 'prettier-yaml)
        (that1guycolin/apheleia-set-yaml-formatter 'yamlfmt))
       (t
        (call-interactively #'that1guycolin/apheleia-set-yaml-formatter)))))

  :bind (:map yaml-ts-mode-map
              ("C-c v" . that1guycolin/apheleia-toggle-yaml-formatter))
  :hook ((yaml-ts-mode . apheleia-mode)
         (yaml-ts-mode . flycheck-mode)
         (yaml-ts-mode . outline-indent-minor-mode)
         (yaml-ts-mode . kirigami-mode)
         (yaml-ts-mode . that1guycolin/flycheck-yaml-checker)
         (yaml-ts-mode . (lambda () (setq-local fill-column 1000))))
  :mode ("\\.yml\\'" "\\.yaml\\'")
  :init
  (add-to-list 'major-mode-remap-alist '(yaml-mode . yaml-ts-mode))
  :config
  (with-eval-after-load 'apheleia
    (setf
     (alist-get 'yamlfmt apheleia-formatters) '("yamlfmt" "--in"  "-")
     (alist-get 'yaml-ts-mode apheleia-mode-alist) 'yamlfmt))

  (with-eval-after-load 'eglot
    (that1guycolin/eglot-remove-mode-servers 'yaml-mode)
    (add-to-list 'eglot-server-programs
                 '((yaml-ts-mode) .
                   (lambda (_interactive _project)
                     (if (and (buffer-file-name)
                              (string-match-p
                               "/\\(?:compose\\|docker-compose\\)\\.ya?ml\\'"
                               (buffer-file-name)))
                         '("docker-compose-langserver" "--stdio")
                       '("yaml-language-server" "--stdio")))))))

(use-package yaml-pro
  :defer t
  :hook (yaml-ts-mode . yaml-pro-mode))



(provide '03-idemacs)
;;; 03-idemacs.el ends here

                                        ; LocalWords:  luadoc

;; Local Variables:
;; byte-compile-warnings: (not docstrings-wide)
;; End:
