;;; ideavim-keys.el -*- lexical-binding: t; -*-
;;
;; Keybinds ported from ../../../.ideavimrc so IntelliJ, Neovim and Emacs share
;; the same muscle memory. Loaded at the end of config.el. Sections follow the
;; order of .ideavimrc.
;;
;; Where ideavim and Doom disagree, the ideavim binding wins. Doom's own
;; SPC w (window) and SPC h (help) keymaps are shared with C-w and C-h, so they
;; are not edited in place: SPC w and SPC h get new keymaps that fall back to
;; Doom's for every key not listed here.
;;
;; Already matching before this file existed: jk -> ESC (evil-escape in
;; config.el), SPC g e next error, SPC e file structure (lsp-bridge-imenu).

;;; Helpers

(defun +ideavim/scroll-down-center ()
  "Like C-d, then recenter (ideavim: <C-d>zz)."
  (interactive)
  (call-interactively #'evil-scroll-down)
  (recenter))

(defun +ideavim/scroll-up-center ()
  "Like C-u, then recenter (ideavim: <C-u>zz)."
  (interactive)
  (call-interactively #'evil-scroll-up)
  (recenter))

(defun +ideavim--recenter (&rest _)
  (recenter))

(defun +ideavim/move-lines (n)
  "Move the lines covered by the visual selection N lines and reselect them.
Negative N moves up. Mirrors ideavim's `:m '>+1<CR>gv=gv'."
  (save-excursion
    (goto-char (point-max))
    (unless (bolp) (insert "\n")))
  (let* ((vbeg (if (evil-visual-state-p) evil-visual-beginning (region-beginning)))
         (vend (if (evil-visual-state-p) evil-visual-end (region-end)))
         (beg (save-excursion (goto-char vbeg) (line-beginning-position)))
         (end (save-excursion
                (goto-char vend)
                (if (and (bolp) (> (point) beg)) (point) (line-beginning-position 2))))
         (text (delete-and-extract-region beg end)))
    (goto-char beg)
    (forward-line n)
    (let ((new-beg (point)) new-end)
      (insert text)
      (setq new-end (point-marker))
      (indent-region new-beg new-end)
      (evil-visual-select new-beg (1- new-end) 'line)
      (set-marker new-end nil))))

(defun +ideavim/move-buffer-to-other-window ()
  "Show this buffer in the other window and the previous buffer here.
Splits first when there is only one window (ideavim: MoveEditorToOppositeTabGroup)."
  (interactive)
  (let ((buf (current-buffer)))
    (when (one-window-p) (split-window-right))
    (switch-to-prev-buffer)
    (other-window 1)
    (switch-to-buffer buf)))

;; Pinned buffers (ideavim: PinActiveEditorTab / CloseAllUnpinnedEditors)
(defvar-local +ideavim-buffer-pinned nil)

(defun +ideavim/toggle-pin-buffer ()
  "Pin or unpin the current buffer."
  (interactive)
  (setq +ideavim-buffer-pinned (not +ideavim-buffer-pinned))
  (message (if +ideavim-buffer-pinned "Pinned buffer" "Unpinned buffer")))

(defun +ideavim/kill-unpinned-buffers ()
  "Kill every file buffer in this workspace that isn't pinned."
  (interactive)
  (dolist (buf (doom-buffer-list))
    (when (and (buffer-file-name buf)
               (not (buffer-local-value '+ideavim-buffer-pinned buf)))
      (kill-buffer buf))))

;; Line bookmarks on top of bookmark.el (ideavim: ToggleBookmark, Goto{Next,Previous}Bookmark)
(defun +ideavim--file-bookmarks ()
  "Bookmarks in the current file as (NAME . POSITION), sorted by position."
  (require 'bookmark)
  (bookmark-maybe-load-default-file)
  (when buffer-file-name
    (let ((file (file-truename buffer-file-name)))
      (sort (delq nil
                  (mapcar (lambda (bm)
                            (let ((f (bookmark-get-filename bm))
                                  (pos (bookmark-get-position bm)))
                              (when (and f pos (string= (file-truename (expand-file-name f)) file))
                                (cons (car bm) pos))))
                          bookmark-alist))
            (lambda (a b) (< (cdr a) (cdr b)))))))

(defun +ideavim/toggle-bookmark ()
  "Bookmark the current line, or remove the bookmark already on it."
  (interactive)
  (let ((here (seq-find (lambda (bm) (<= (line-beginning-position) (cdr bm) (line-end-position)))
                        (+ideavim--file-bookmarks))))
    (if here
        (progn (bookmark-delete (car here))
               (message "Removed bookmark %s" (car here)))
      (let ((name (format "%s:%d" (buffer-name) (line-number-at-pos))))
        (bookmark-set name)
        (message "Bookmarked %s" name)))))

(defun +ideavim/next-bookmark ()
  "Jump to the next bookmark in this file."
  (interactive)
  (let ((bm (seq-find (lambda (bm) (> (cdr bm) (line-end-position))) (+ideavim--file-bookmarks))))
    (if bm (goto-char (cdr bm)) (user-error "No next bookmark in this file"))))

(defun +ideavim/previous-bookmark ()
  "Jump to the previous bookmark in this file."
  (interactive)
  (let ((bm (seq-find (lambda (bm) (< (cdr bm) (line-beginning-position)))
                      (reverse (+ideavim--file-bookmarks)))))
    (if bm (goto-char (cdr bm)) (user-error "No previous bookmark in this file"))))

(defun +ideavim/show-compilation ()
  "Show the last compilation buffer (ideavim: ActivateBuildToolWindow)."
  (interactive)
  (if-let* ((buf (get-buffer "*compilation*")))
      (display-buffer buf)
    (user-error "Nothing has been compiled yet")))

(defun +ideavim/open-pull-request ()
  "Open the current branch's pull request in the browser (needs the gh CLI)."
  (interactive)
  (if (executable-find "gh")
      (start-process "gh-pr-view" nil "gh" "pr" "view" "--web")
    (user-error "The gh CLI isn't installed")))

;;; General

(map! :leader :desc "Visual block mode" "v" #'evil-visual-block)

(map! :n "C-d" #'+ideavim/scroll-down-center
      :n "C-u" #'+ideavim/scroll-up-center)

(map! :v "J" (cmd! (+ideavim/move-lines 1))
      :v "K" (cmd! (+ideavim/move-lines -1)))

;; n / N keep the match in the middle of the screen
(after! evil
  (advice-add #'evil-ex-search-next :after #'+ideavim--recenter)
  (advice-add #'evil-ex-search-previous :after #'+ideavim--recenter)
  (advice-add #'evil-search-next :after #'+ideavim--recenter)
  (advice-add #'evil-search-previous :after #'+ideavim--recenter))

;;; Tabs, panes and jumps

;; previous / next tab (buffer). evil-mc also wants C-n / C-p, so take them back.
(map! :n "C-p" #'previous-buffer
      :n "C-n" #'next-buffer)
(after! evil-mc
  (map! :map evil-mc-key-map
        :nv "C-n" nil
        :nv "C-p" nil))

;; pane navigation. Note: this takes C-h away from help in normal state;
;; help is still on F1 and SPC h.
(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

;; s -> AceJump. evil-snipe normally owns s/S; keep its f/t override but free s.
(remove-hook 'doom-first-input-hook #'evil-snipe-mode)
(map! :n "s" #'evil-avy-goto-char-timer)

;; clone caret below / above
(map! :leader
      :desc "Add cursor below" "j" #'evil-mc-make-cursor-move-next-line
      :desc "Add cursor above" "u" #'evil-mc-make-cursor-move-prev-line)

;;; Window commands (SPC w)

(after! evil
  (defvar +ideavim-window-map
    (let ((map (make-sparse-keymap)))
      (set-keymap-parent map evil-window-map)
      (define-key map "v" #'evil-window-vsplit)
      (define-key map "h" #'evil-window-split)
      (define-key map "u" #'evil-window-delete)
      (define-key map "m" #'+ideavim/move-buffer-to-other-window)
      (define-key map "b" #'evil-jump-backward)
      (define-key map "f" #'evil-jump-forward)
      map)
    "SPC w: ideavim window commands on top of `evil-window-map'.")
  (map! :leader :desc "window" "w" +ideavim-window-map))

;;; Fuzzier, files and display

(map! :leader
      (:prefix ("f" . "file")
       :desc "Find file"                "f" #'projectile-find-file
       :desc "Move file"                "m" #'doom/move-this-file
       :desc "Find git file"            "v" #'projectile-find-file
       :desc "Grep in project"          "g" #'+default/search-project
       :desc "Recent files"             "r" #'consult-recent-file
       :desc "Find in files"            "c" #'+default/search-project
       :desc "Recent locations"         "l" #'evil-collection-consult-jump-list
       :desc "New scratch file"         "s" #'doom/open-scratch-buffer
       :desc "Toggle file tree"         "e" #'+treemacs/toggle
       :desc "Open file"                "o" #'find-file
       :desc "Local history (vundo)"    "h" #'vundo
       :desc "Select file in tree"      "i" #'treemacs-find-file
       :desc "Replace in path"          "p" #'projectile-replace)

      (:prefix ("t" . "toggle/tabs")
       :desc "Pin active tab"           "p" #'+ideavim/toggle-pin-buffer
       (:prefix ("g" . "go to tab (workspace)")
        :desc "Tab 1" "1" #'+workspace/switch-to-0
        :desc "Tab 2" "2" #'+workspace/switch-to-1
        :desc "Tab 3" "3" #'+workspace/switch-to-2
        :desc "Tab 4" "4" #'+workspace/switch-to-3
        :desc "Tab 5" "5" #'+workspace/switch-to-4
        :desc "Tab 6" "6" #'+workspace/switch-to-5
        :desc "Tab 7" "7" #'+workspace/switch-to-6
        :desc "Tab 8" "8" #'+workspace/switch-to-7
        :desc "Tab 9" "9" #'+workspace/switch-to-8)
       :desc "Close current tab"        "x" #'kill-current-buffer
       :desc "Close all tabs"           "X" #'doom/kill-all-buffers
       :desc "Close all but active"     "A" #'doom/kill-other-buffers
       :desc "Close all unpinned"       "P" #'+ideavim/kill-unpinned-buffers)

      (:prefix ("D" . "display")
       :desc "Distraction-free mode"    "d" #'+zen/toggle
       :desc "Zen mode"                 "z" #'+zen/toggle-fullscreen
       :desc "Full screen"              "f" #'toggle-frame-fullscreen)

      (:prefix ("y" . "copy path")
       :desc "Copy absolute path"       "a" #'+default/yank-buffer-path
       :desc "Copy path from root"      "y" #'+default/yank-buffer-path-relative-to-project)

      (:prefix ("T" . "tools")
       :desc "Recent projects"          "p" #'projectile-switch-project
       :desc "Inspect code"             "i i" #'lsp-bridge-diagnostic-list))

;;; Run and test (compile / projectile / quickrun)

(map! :leader
      (:prefix ("r" . "run")
       :desc "Run menu"                 "m" #'projectile-run-project
       :desc "Run current file"         "n" #'+eval/buffer
       :desc "Context run (file)"       "c" #'+eval/buffer
       :desc "Choose run command"       "r" #'compile
       :desc "Run tests"                "t" #'projectile-test-project
       :desc "Stop"                     "s" #'kill-compilation
       :desc "Rerun"                    "C" #'recompile
       :desc "Run output window"        "b" #'+ideavim/show-compilation))

;;; Debug (dap-mode; adapters still need configuring in config.el)

(map! :leader
      (:prefix ("d" . "debug")
       :desc "Debug (last config)"      "x" #'dap-debug-last
       :desc "Context debug"            "c" #'dap-debug
       :desc "View breakpoints"         "v" (cmd! (require 'dap-ui) (dap-ui-breakpoints))
       :desc "Toggle breakpoint"        "b" #'dap-breakpoint-toggle
       :desc "Edit breakpoint"          "e" #'dap-breakpoint-condition
       :desc "Debug tool window"        "t" (cmd! (require 'dap-ui) (call-interactively #'dap-ui-many-windows-mode))
       :desc "Step into"                "i" #'dap-step-in
       :desc "Step over"                "o" #'dap-next
       :desc "Resume"                   "r" #'dap-continue
       :desc "Evaluate expression"      "R" (cmd! (if (use-region-p)
                                                      (dap-eval-region (region-beginning) (region-end))
                                                    (dap-eval-thing-at-point)))))

;;; Refactoring and editing (lsp-bridge; all of these also act on a visual selection)

(map! :leader
      (:prefix ("l" . "language")
       :desc "Refactor quick list"      "l" (cmd! (lsp-bridge-code-action "refactor"))
       :desc "Rename"                   "r" #'lsp-bridge-rename
       :desc "Introduce variable"       "v" (cmd! (lsp-bridge-code-action "refactor.extract.variable"))
       :desc "Inline"                   "i" (cmd! (lsp-bridge-code-action "refactor.inline"))
       :desc "Introduce field"          "f" (cmd! (lsp-bridge-code-action "refactor.extract.field"))
       :desc "Extract method"           "m" (cmd! (lsp-bridge-code-action "refactor.extract.function"))
       :desc "Introduce constant"       "C" (cmd! (lsp-bridge-code-action "refactor.extract.constant"))
       :desc "Introduce parameter"      "p" (cmd! (lsp-bridge-code-action "refactor.introduce.parameter"))
       :desc "Show intention actions"   "a" #'lsp-bridge-code-action
       :desc "Reformat code"            "R" #'+format/region-or-buffer
       :desc "Inspect code"             "I" #'lsp-bridge-diagnostic-list
       :desc "Generate"                 "G" (cmd! (lsp-bridge-code-action "source"))
       :desc "Refactoring menu"         "t" (cmd! (lsp-bridge-code-action "refactor"))))

;;; Bookmarks (bookmark.el; `m' is left as evil's mark, the mnemonic bookmark)

(map! :leader
      :desc "Show bookmarks"            "i" #'consult-bookmark
      (:prefix ("b" . "bookmarks/buffer")
       :desc "Bookmark menu"            "m" #'bookmark-bmenu-list
       :desc "Show bookmarks"           "s" #'consult-bookmark
       :desc "Bookmark tool window"     "t" #'bookmark-bmenu-list
       :desc "Toggle bookmark"          "b" #'+ideavim/toggle-bookmark
       :desc "Edit bookmark"            "e" #'bookmark-rename
       :desc "Previous bookmark"        "p" #'+ideavim/previous-bookmark
       :desc "Next bookmark"            "n" #'+ideavim/next-bookmark
       :desc "Mnemonic bookmark (mark)" "f" #'evil-set-marker
       :desc "Rename bookmark"          "r" #'bookmark-rename))
(map! :n "C-t" #'consult-bookmark)

;;; Code navigation

(map! :leader
      (:prefix ("g" . "go to/git")
       :desc "Go to declaration"        "d" #'lsp-bridge-find-def
       :desc "Go to type declaration"   "D" #'lsp-bridge-find-type-def
       :desc "Go to type declaration"   "y" #'lsp-bridge-find-type-def
       :desc "Go to implementation"     "i" #'lsp-bridge-find-impl)
      :desc "Quick documentation"       "k" #'lsp-bridge-popup-documentation)
(defun +ideavim/hover-info ()
  "Show the error under point, or the documentation for the symbol at point.
Press K again right after an error is shown to see the documentation too.
Mirrors IntelliJ's ShowHoverInfo (ideavim: K)."
  (interactive)
  (let ((ol (and (fboundp 'lsp-bridge-diagnostic-overlay-at-point)
                 (lsp-bridge-diagnostic-overlay-at-point))))
    (if (and ol (not (eq last-command this-command)))
        (lsp-bridge-diagnostic-show-tooltip ol)
      (lsp-bridge-popup-documentation))))
(map! :n "K" #'+ideavim/hover-info)

;;; Search

(map! :leader
      (:prefix ("s" . "search")
       :desc "Search everywhere"        "S" #'consult-buffer
       :desc "Find usages"              "u" #'lsp-bridge-find-references
       :desc "Search action"            "a" #'execute-extended-command
       :desc "Search class"             "c" #'lsp-bridge-workspace-list-symbols
       :desc "Search file"              "f" #'projectile-find-file
       :desc "Search symbol"            "s" #'lsp-bridge-workspace-list-symbols
       :desc "Search text"              "t" #'+default/search-project
       :desc "Find in file"             "e" #'+default/search-buffer))

;;; Version control (magit, SPC G)

(map! :leader
      (:prefix ("G" . "git")
       :desc "Show local changes"       "c" #'magit-diff-working-tree
       :desc "Branches"                 "b" #'magit-branch-checkout
       :desc "Fetch"                    "f" #'magit-fetch
       :desc "Push"                     "p" #'magit-push
       :desc "Open pull request"        "o" #'+ideavim/open-pull-request
       :desc "Git menu"                 "m" #'magit-dispatch
       :desc "Commit"                   "g" #'magit-commit
       :desc "Annotate (blame)"         "a" #'magit-blame-addition
       :desc "Git status window"        "t" #'magit-status
       :desc "Update project (pull)"    "u" #'magit-pull))

;;; History (SPC h; every other key still falls through to Doom's help)

(defvar +ideavim-history-map
  (let ((map (make-sparse-keymap)))
    (set-keymap-parent map help-map)
    (define-key map "h" #'magit-diff-buffer-file)
    (define-key map "f" #'magit-log-buffer-file)
    (define-key map "g" #'magit-log-buffer-file) ; restricts to the region when one is active
    (define-key map "d" #'magit-diff-dwim)
    (define-key map "l" #'vundo)
    (define-key map "s" #'vundo)
    (define-key map "r" #'goto-last-change)
    (define-key map "u" #'vundo)
    map)
  "SPC h: ideavim history commands on top of `help-map'.")
(map! :leader :desc "history/help" "h" +ideavim-history-map)

;;; ideavim-keys.el ends here
