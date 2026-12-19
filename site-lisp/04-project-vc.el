;;; 04-project-vc.el --- Projects & Workspaces -*- lexical-binding: t; -*-

;;; Packages included:

;; consult-project-extra, diff-hl, disproject, envrc, fj, forge,
;; git-commit-ts-mode, git-link, git-modes, hydra, magit, magit-todos, project,
;; project-treemacs, scratch, shr-tag-pre-highlight, tabspaces, treemacs,
;; treemacs-magit, with-editor

;;; Commentary:

;; Packages to assist with project management in Emacs. The first section
;; focuses on the built-in `project.el' package, which is fortunately so robust
;; as-is that most of the additional packages are small quality of life
;; improvements. The middle portion of this file is dedicated to
;; version-control, which in Emacs is synonymous with `magit'. The typical
;; `magit' toolchain is configured to my personal preferences. The third and
;; final section of the config focuses on treemacs, which provides a utilitarian
;; & user-friendly side-buffer containing the current project's directory.
;;
;; `Project.el' & related packages are loaded with `:demand t'; `magit' &
;; `treemacs' related packages are deferred.

;;; Code:

(declare-function no-littering-expand-etc-file-name "no-littering")
(defvar android-home)
(defvar elpaca-directory)
(defvar that1guycolin/projects-directory)
(defvar that1guycolin/scripts-directory)
(defvar org-directory)


;;; Projects:

(use-package project
  :ensure nil
  :demand t
  :preface
  (defcustom that1guycolin/project--parent-directories '()
    "List of parent directories which project repositories are stored under."
    :group 'that1guycolin
    :type '(repeat (choice string symbol)))

  (defcustom that1guycolin/project--standalones '()
    "List of directories containing non-grouped, individual project repos."
    :group 'that1guycolin
    :type '(repeat (choice string symbol)))

  (defun that1guycolin/project--add-to-list (var dir-list)
    "Add existing dirs from DIR-LIST to VAR."
    (declare (indent defun))
    (unless (listp dir-list)
      (user-error "%s is not a list" dir-list))
    (mapc (lambda (d)
            (let ((d-path (expand-file-name d)))
              (when (file-exists-p d-path)
                (add-to-list var d-path))))
          dir-list))
  
  (defun that1guycolin/project--current-root ()
    "Return the current project's root directory or nil if not in project."
    (when-let* ((project (project-current nil)))
      (project-root project)))

  (defun that1guycolin/project-clear-projects (&optional print-message)
    "Remove all projects from `project-known-project-roots'."
    (interactive "p")
    (let ((project-roots (project-known-project-roots)))
      (if (= (length project-roots) 0)
          (when print-message
            (message "Projects list is already empty"))
        (progn
          (mapc #'project-forget-project project-roots)
          (message "Cleared all projects")))))
  
  (defun that1guycolin/project-reset-projects ()
    "Clear the project list and repopulate it."
    (interactive)
    (that1guycolin/project-clear-projects)
    ;; Scan these directories recursively
    (mapc (lambda (d) (when (file-exists-p d)
                        (project-remember-projects-under d t)))
          that1guycolin/project--parent-directories)
    ;; Scan these directories (but not their subdirectories)
    (mapc (lambda (d) (when (file-exists-p d)
                        (project-remember-projects-under d)))
          that1guycolin/project--standalones)
    (message "Successfully repopulated projects list"))

  :functions (project-remember-projects-under)
  :init
  (setq
   project-list-file (no-littering-expand-etc-file-name "project-list.eld")
   project-list-exclude (mapcar #'regexp-quote
                                (list (expand-file-name elpaca-directory)
                                      "~/dotfiles/media/"
                                      "~/dotfiles/terminals/"
                                      "~/projects/guix-base/source/")))
  (that1guycolin/project--add-to-list
    'that1guycolin/project--parent-directories
    `(,that1guycolin/projects-directory ,that1guycolin/scripts-directory))
  (that1guycolin/project--add-to-list 'that1guycolin/project--standalones
    `(,user-emacs-directory ,org-directory "~/dotfiles"))
  :custom (project-vc-ignores '("^node_modules$" "^\\.venv$" "^\\.uv$")))

(use-package disproject
  :after (project)
  :defer t
  :bind (:map ctl-x-map ("p" . disproject-dispatch))
  :config (transient-append-suffix 'disproject-dispatch "M-x"
            '("R" "Reset Projects" that1guycolin/project-reset-projects)))

(use-package consult-project-extra
  :demand t
  :custom (consult-project-function #'consult-project-extra-project-fn)
  :config (with-eval-after-load 'disproject
            (transient-append-suffix 'disproject-dispatch "&"
              '("C f" "Consult Project Find" consult-project-extra-find))
            (transient-append-suffix 'disproject-dispatch "C f"
              '("C o" "C. P. Find Other Window"
                consult-project-extra-find-other-window))))

(use-package envrc
  :demand t
  :functions (envrc-global-mode)
  :config (envrc-global-mode 1))

(use-package tabspaces
  :defer t
  :preface
  (defun that1guycolin/consult-tabspaces ()
    "Determine how consult handles the buffer list based on `tabspaces-mode'."
    (if tabspaces-mode
        (setq consult-buffer-list-function #'tabspaces-local-buffer-list)
      (setq consult-buffer-list-function #'buffer-list)))
  
  :hook ((elpaca-after-init-hook . (lambda ()
                                     (run-with-timer 5 nil #'tabspaces-mode)))
         (tabspaces-mode . that1guycolin/consult-tabspaces))
  :functions (tabspaces-local-buffer-list
              tabspaces-mode tabspaces-open-or-create-project-and-workspace)
  :custom
  (tab-bar-new-tab-choice "*scratch*")
  (tabspaces-exclude-buffers '("*Messages*" "*Compile-Log*"))
  (tabspaces-fully-resolve-paths t)
  (tabspaces-include-buffers '("*scratch*"))
  (tabspaces-initialize-project-with-todo t)
  (tabspaces-keymap-prefix (kbd "M-p"))
  (tabspaces-project-switch-opens-workspace t)
  (tabspaces-remove-to-default nil)
  (tabspaces-session t)
  (tabspaces-session-auto-restore nil)
  (tabspaces-session-auto-save-delay 180)
  (tabspaces-session-file (no-littering-expand-etc-file-name "tabsession.el"))
  (tabspaces-session-project-session-store
   (no-littering-expand-etc-file-name "tabspaces-sessions"))
  (tabspaces-todo-file-name "TODO.org")
  (tabspaces-use-filtered-buffers-as-default t)
  :config
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements tabspaces-command-map
      "C" "Clear Buffers"
      "b" "Switch to Buffer"
      "d" "Close Workspace"
      "k" "Kill Buffers & Close Workspace"
      "n" "Rename Workspace"
      "o" "Open Project in New Workspace"
      "r" "Remove Current Buffer"
      "R" "Remove Selected Buffer"
      "s" "Switch Workspace"
      "t" "Switch Buffer & Tab"
      "w" "Show Workspaces"
      "T" "Toggle Echo Area Display")))

(use-package scratch
  :defer t
  :bind ("C-c s" . scratch))


;;; VC/Git:

(use-package with-editor
  :defer t
  :commands (with-editor-export-editor))

(use-package magit
  :defer t
  :bind (("C-x g"   . magit-status)
         ("C-x M-g" . magit-dispatch)
         ("C-c M-g" . magit-file-dispatch))
  :functions (magit-save-repository-buffers)
  :defines (magit-mode-map)
  :custom
  (magit-refresh-status-buffer t)
  (magit-define-global-key-bindings 'default)
  :config (magit-save-repository-buffers))

(use-package forge
  :after (magit)
  :demand t
  :custom (forge-pull-notifications t))

(use-package fj
  :demand t
  :bind ("C-x j" . fj-list-own-repos)
  :defines (fj-host fj-user)
  :config
  (setq
   fj-host "https://codeberg.org"
   fj-user "that1guycolin"))

(use-package shr-tag-pre-highlight
  :after (shr)
  :defer t
  :hook ((fj-commits-mode
          fj-compose-mode fj-issue-tl-mode fj-item-view-mode
          fj-compose-comment-mode) . shr-tag-pre-highlight)
  :config (add-to-list 'shr-external-rendering-functions
                       '(pre . shr-tag-pre-highlight)))

(use-package diff-hl
  :defer t
  :bind ("C-x v o" . diff-hl-mode)
  :hook (((conf-mode prog-mode text-mode) . diff-hl-mode)
         (magit-post-refresh    . diff-hl-magit-post-refresh))
  :functions (diff-hl-diff-goto-hunk
              diff-hl-next-hunk diff-hl-previous-hunk diff-hl-revert-hunk
              diff-hl-show-hunk diff-hl-show-hunk-next
              diff-hl-show-hunk-previous diff-hl-stage-dwim)
  :custom (diff-hl-show-staged-changes nil)
  :config
  (defvar-keymap that1guycolin/diff-hl-functions
    :doc "Functions to use in diff-hl-mode."
    "*" #'diff-hl-show-hunk
    "=" #'diff-hl-diff-goto-hunk
    "S" #'diff-hl-stage-dwim
    "n" #'diff-hl-revert-hunk
    "[" #'diff-hl-previous-hunk
    "]" #'diff-hl-next-hunk
    "{" #'diff-hl-show-hunk-previous
    "}" #'diff-hl-show-hunk-next)
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements
      that1guycolin/diff-hl-functions
      "*" "Show Hunk"
      "=" "Goto Hunk"
      "S" "Stage"
      "n" "Revert"
      "[" "Previous Hunk"
      "]" "Next Hunk"
      "{" "Show Prev. Hunk"
      "}" "Show Next Hunk"))
  (keymap-global-set "C-x v ?" that1guycolin/diff-hl-functions))

(use-package git-commit-ts-mode
  :after (treesit)
  :defer t
  :hook (git-commit-setup . git-commit-ts-mode)
  :custom (git-commit-major-mode #'git-commit-ts-mode))

(use-package git-link
  :defer t
  :preface
  (defvar-keymap that1guycolin/git-link-functions-map
    :doc "Useful functions from the package `git-link'."
    "l" #'git-link
    "c" #'git-link-commit
    "h" #'git-link-homepage)
  (with-eval-after-load 'which-key
    (which-key-add-keymap-based-replacements
      that1guycolin/git-link-functions-map
      "l" "Link to current buffer"
      "c" "Link to specified commit"
      "h" "Link to repo homepage"))
  :bind-keymap ("C-c g" . that1guycolin/git-link-functions-map)
  :functions (git-link git-link-commit git-link-homepage))

(use-package git-modes
  :defer t
  :mode ("\\.dockerignore\\'" . gitignore-mode))

(use-package magit-todos
  :defer t
  :hook (magit-mode . magit-todos-mode))


;;; Treemacs:

(use-package treemacs
  :ensure (:wait t)
  :after (hydra)
  :demand t
  :preface
  (defun that1guycolin/treemacs-toggle-project-follow-mode ()
    "If `treemacs-project-follow-mode' is active, deactivate it.
If it is not active, activate it."
    (interactive)
    (if (bound-and-true-p treemacs-project-follow-mode)
        (progn
          (treemacs-project-follow-mode -1)
          (message "Deactivated `treemacs-project-follow-mode'"))
      (progn
        (treemacs-project-follow-mode 1)
        (message "Activated `treemacs-project-follow-mode'"))))

  (defun that1guycolin/treemacs--workspace-entry (project)
    "Create a treemacs workspace entry for PROJECT."
    (let* ((p-location (car project))
           (p-name (file-name-nondirectory
                    (directory-file-name p-location))))
      (insert "* " p-name
              "\n** " p-name
              "\n - path :: " p-location "\n")))
  
  (defun that1guycolin/treemacs-project-workspaces ()
    "Ensure all project.el projects have an entry in `treemacs-workspaces'."
    (interactive)
    (unless (string= (buffer-name) "*Edit Treemacs Workspaces*")
      (user-error "Only use when editing treemacs workspaces"))
    (mapc #'that1guycolin/treemacs--workspace-entry project--list))

  (defun that1guycolin/close-treemacs (&rest _args)
    "If a treemacs window exists, close it."
    (when (eq 'visible (treemacs-current-visibility))
      (treemacs)))

  :bind ((:map ctl-x-map
               ("C-t" . treemacs))
         (:map treemacs-mode-map
               ("t p" . that1guycolin/treemacs-toggle-project-follow-mode)
               ("^" . treemacs-root-up)))
  :functions (treemacs--select-workspace-by-name
              treemacs-filewatch-mode treemacs-follow-mode
              treemacs-fringe-indicator-mode treemacs-git-commit-diff-mode
              treemacs-git-mode treemacs-hide-gitignored-files-mode
              treemacs-project-follow-mode treemacs-set-scope-type
              treemacs-start-on-boot)
  :defines (treemacs-mode-map)
  :init (treemacs-start-on-boot)
  :custom
  (treemacs-collapse-dirs 0)
  (treemacs-eldoc-display 'detailed)
  (treemacs-is-never-other-window t)
  (treemacs-missing-project-action 'remove)
  (treemacs-project-follow-into-home nil)
  (treemacs-RET-actions-config
   '((root-node-open    .       treemacs-toggle-node)
     (root-node-closed  .       treemacs-toggle-node)
     (dir-node-open     .       treemacs-visit-node-default)
     (dir-node-closed   .       treemacs-visit-node-default)
     (file-node-open    .       treemacs-visit-node-default)
     (file-node-closed  .       treemacs-visit-node-default)
     (tag-node-open     .       treemacs-toggle-node-prefer-tag-visit)
     (tag-node-closed   .       treemacs-toggle-node-prefer-tag-visit)
     (tag-node          .       treemacs-visit-node-default)))
  (treemacs-show-hidden-files t)
  (treemacs-silent-filewatch t)
  (treemacs-silent-refresh t)
  (treemacs-width 35)
  :config
  (treemacs-follow-mode 1)
  (treemacs-filewatch-mode 1)
  (treemacs-fringe-indicator-mode 'only-when-focused)
  (treemacs-git-mode 'deferred)
  (when treemacs-python-executable
    (treemacs-git-commit-diff-mode 1))
  (when (executable-find "git")
    (if treemacs-python-executable
        (treemacs-git-mode 'deferred)
      (treemacs-git-mode 'simple)))
  (treemacs-hide-gitignored-files-mode 1)
  (advice-add 'disproject-dispatch :before #'that1guycolin/close-treemacs))

(use-package treemacs-tab-bar
  :after (treemacs)
  :demand t
  :config (treemacs-set-scope-type 'Tabs))

(use-package treemacs-magit
  :after (:all magit treemacs)
  :demand t)


(provide '04-project-vc)
;;; 04-project-vc.el ends here
