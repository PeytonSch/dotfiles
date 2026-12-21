;;; search-popup.el -*- lexical-binding: t; -*-
;;
;; IntelliJ-style "Find in Files" popup for project text search
;; (SPC s p, SPC s t, consult-ripgrep, and any other consult grep command),
;; also used by the C-e recent files picker.
;;
;; The search opens as a floating window centered in the frame, split in two:
;;
;;   +---------------------------+----------------------------------+
;;   | Search: foo               | src/app/thing.ts:42              |
;;   | src/app/thing.ts:42: foo  |   40  const a = 1;               |
;;   | src/lib/util.ts:7:  foo() |   41                             |
;;   | ...                       | > 42  foo(a);                    |
;;   +---------------------------+----------------------------------+
;;
;; Left: the vertico results list (shown with vertico-posframe).
;; Right: the code around the selected match, with syntax highlighting.
;; RET jumps to the match as usual; C-g closes everything.
;;
;; Loaded from config.el. Needs the posframe and vertico-posframe packages.

(defvar +search-popup-width 0.9
  "Popup width, as a fraction of the frame width.")
(defvar +search-popup-list-share 0.42
  "Share of the popup width used by the results list on the left.")
(defvar +search-popup-max-columns 240
  "Never make the popup wider than this many columns.")
(defvar +search-popup-lines 24
  "Height of the popup in lines (the results list shows one fewer).")

(defconst +search-popup--buffer " *search-popup-preview*")

(defun +search-popup--enabled-p ()
  (and (display-graphic-p) (fboundp 'posframe-workable-p) (posframe-workable-p)))

(defun +search-popup--geometry ()
  "Return (LIST-COLS PREVIEW-COLS LINES LEFT-PX TOP-PX) for the selected frame."
  (let* ((frame (selected-frame))
         (cw (frame-char-width frame))
         (lh (frame-char-height frame))
         (total (min +search-popup-max-columns
                     (floor (* (frame-width frame) +search-popup-width))))
         (list-cols (floor (* total +search-popup-list-share)))
         ;; Leave room for the two borders between the frames.
         (preview-cols (- total list-cols 2))
         (lines (min +search-popup-lines (- (frame-height frame) 4)))
         (left (max 0 (/ (- (frame-pixel-width frame) (* total cw)) 2)))
         (top (max 0 (/ (- (frame-pixel-height frame) (* lines lh)) 2))))
    (list list-cols preview-cols lines left top)))

;;; Left half: the results list

(defun +search-popup--list-poshandler (_info)
  (pcase-let ((`(,_ ,_ ,_ ,left ,top) (+search-popup--geometry)))
    (cons left top)))

(defun +search-popup--list-size (_buffer)
  (pcase-let ((`(,cols ,_ ,lines ,_ ,_) (+search-popup--geometry)))
    (list :width cols :height lines :min-width cols :min-height lines)))

;;; Right half: the preview

(defun +search-popup--preview-poshandler (_info)
  "Place the preview just right of the results list frame."
  (pcase-let ((`(,list-cols ,_ ,_ ,left ,top) (+search-popup--geometry)))
    (let ((fringes (+ (or (alist-get 'left-fringe vertico-posframe-parameters) 0)
                      (or (alist-get 'right-fringe vertico-posframe-parameters) 0)))
          (borders (* 2 vertico-posframe-border-width)))
      (cons (+ left (* list-cols (frame-char-width)) fringes borders) top))))

(defun +search-popup--hide ()
  (when (fboundp 'posframe-hide)
    (posframe-hide +search-popup--buffer)))

(defun +search-popup--render (buf pos matches lines)
  "Fill the preview buffer with LINES lines of BUF centered on POS.
MATCHES are (BEG . END) offsets from POS to highlight."
  (let* ((dir default-directory)   ; the search root, while in the minibuffer
         (file (or (buffer-file-name buf) (buffer-name buf)))
         line-no text start-line)
    (with-current-buffer buf
      (save-excursion
        (save-restriction
          (widen)
          (goto-char pos)
          (setq line-no (line-number-at-pos))
          (let* ((ctx (/ (1- lines) 2))
                 (beg (progn (forward-line (- ctx)) (point)))
                 (end (progn (goto-char beg) (forward-line (1- lines)) (line-end-position))))
            (setq start-line (line-number-at-pos beg))
            (ignore-errors (font-lock-ensure beg end))
            (setq text (buffer-substring beg end))
            ;; Highlight the matched text, relative to the copied region.
            (dolist (m matches)
              (let ((b (- (+ pos (car m)) beg))
                    (e (- (+ pos (cdr m)) beg)))
                (when (and (>= b 0) (<= e (length text)) (< b e))
                  (add-face-text-property b e 'consult-preview-match nil text))))))))
    (with-current-buffer (get-buffer-create +search-popup--buffer)
      (let ((inhibit-read-only t)
            (width (length (number-to-string (+ start-line lines)))))
        (erase-buffer)
        (insert (propertize (format " %s:%d\n"
                                    (if (file-in-directory-p file dir)
                                        (file-relative-name file dir)
                                      (abbreviate-file-name file))
                                    line-no)
                            'face 'font-lock-comment-face))
        (let ((n start-line))
          (dolist (l (split-string text "\n"))
            (let ((current (= n line-no)))
              (insert (propertize (format (format "%%%dd " width) n)
                                  'face (if current 'line-number-current-line 'line-number))
                      l "\n")
              (when current
                (add-face-text-property (line-beginning-position 0) (line-beginning-position)
                                        'consult-preview-line t)))
            (setq n (1+ n))))
        (setq-local truncate-lines t)))))

(defun +search-popup--show-preview (cand open)
  "Preview grep candidate CAND, opening its file with OPEN."
  (let* ((loc (ignore-errors (consult--grep-position cand open)))
         (marker (if (consp loc) (car loc) loc)))
    (if (and (markerp marker) (marker-buffer marker))
        (+search-popup--show (marker-buffer marker) (marker-position marker)
                             (and (consp loc) (cdr loc)))
      (+search-popup--hide))))

(defun +search-popup--show (buf pos matches)
  "Show BUF around POS in the right half of the popup."
  (pcase-let ((`(,_ ,cols ,lines ,_ ,_) (+search-popup--geometry)))
    (+search-popup--render buf pos matches (1- lines))
    (posframe-show +search-popup--buffer
                   :poshandler #'+search-popup--preview-poshandler
                   :width cols :height lines :min-width cols :min-height lines
                   :border-width 2
                   :border-color (face-attribute 'vertico-posframe-border :background nil t)
                   :background-color (face-attribute 'default :background nil t)
                   :lines-truncate t
                   :accept-focus nil)))

(defun +search-popup--wrap-state (state)
  "Show grep previews in the popup's right half instead of the main window."
  (if (not (+search-popup--enabled-p))
      state
    (let ((open (consult--temporary-files)))
      (lambda (action cand)
        (pcase action
          ('preview (if cand
                        (+search-popup--show-preview cand open)
                      (+search-popup--hide)))
          ('exit (+search-popup--hide)
                 (funcall open)     ; close files opened only for the preview
                 (funcall state action cand))
          (_ (funcall state action cand)))))))

(defun +search-popup-file-state ()
  "Consult state for file candidates that previews in the popup's right half.
Used by the C-e recent files picker in config.el."
  (let ((state (consult--file-state)))
    (if (not (+search-popup--enabled-p))
        state
      (let ((open (consult--temporary-files)))
        (lambda (action cand)
          (pcase action
            ('preview
             (let ((buf (and cand (ignore-errors (funcall open cand)))))
               (if (buffer-live-p buf)
                   (+search-popup--show buf (with-current-buffer buf (point)) nil)
                 (+search-popup--hide))))
            ('exit (+search-popup--hide)
                   (funcall open)
                   (funcall state action cand))
            (_ (funcall state action cand))))))))

(after! consult
  (advice-add 'consult--grep-state :filter-return #'+search-popup--wrap-state)
  ;; Doom only previews searches on C-SPC; preview as you move instead.
  (consult-customize
   consult-ripgrep consult-git-grep consult-grep
   +default/search-project +default/search-other-project
   +default/search-project-for-symbol-at-point
   +default/search-cwd +default/search-other-cwd
   :preview-key '(:debounce 0.15 any)))

(defconst +search-popup--multiform-settings
  '(posframe
    (vertico-count . 23)
    (vertico-posframe-poshandler . +search-popup--list-poshandler)
    (vertico-posframe-size-function . +search-popup--list-size)))

(after! vertico-posframe
  (add-to-list 'vertico-multiform-categories
               (cons 'consult-grep +search-popup--multiform-settings))
  (add-to-list 'vertico-multiform-commands
               (cons '+peyton/recent-file +search-popup--multiform-settings)))

(add-hook 'minibuffer-exit-hook #'+search-popup--hide)
