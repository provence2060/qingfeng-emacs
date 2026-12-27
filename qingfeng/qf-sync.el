;;; qf-sync.el --- Single-master SyncTeX preview  -*- lexical-binding: t; -*-

(require 'qf-work)

(defvar-local qf-sync-source nil)
(defvar-local qf-sync-page nil)
(defvar-local qf-sync-stamp nil)
(defvar-local qf-sync-pixels nil)

(defun qf-sync-call (program &rest args)
  "Run PROGRAM directly, returning UTF-8 SyncTeX output or raw PNG bytes."
  (unless (executable-find program) (user-error "没有找到 %s" program))
  (let ((binary (equal program "pdftoppm"))
        (process-environment (copy-sequence process-environment)))
    (setenv "SYNCTEX_EDITOR" nil)
    (setenv "SYNCTEX_VIEWER" nil)
    (with-temp-buffer
      (when binary (set-buffer-multibyte nil))
      (let ((coding-system-for-read (if binary 'binary 'utf-8-unix))
            (coding-system-for-write 'utf-8-unix))
        (unless (equal 0 (apply #'call-process program nil '(t nil) nil args))
          (user-error "%s 运行失败，请检查编译结果" program)))
      (buffer-string))))

(defun qf-sync-files (source)
  "Return the current PDF and file timestamps for a saved local master."
  (unless (buffer-live-p source) (user-error "源稿已关闭，请重新打开"))
  (with-current-buffer source
    (let* ((file (qf-source)) (pdf (qf-preview-pdf file))
           (index (file-name-with-extension pdf "synctex.gz")))
      (unless (and (equal (file-name-extension file) "tex")
                   (verify-visited-file-modtime source)
                   (file-regular-p index) (not (file-newer-than-file-p file index)))
        (user-error "同步信息不可用，请检查主稿并用 C-c q b 重新编译"))
      (cons pdf (mapcar (lambda (f) (file-attribute-modification-time (file-attributes f)))
                        (list file pdf index))))))

(defun qf-sync-frame-end ()
  "Return the closing line of a conventional Beamer frame containing point.
Beamer often records the entire slide at its closing command."
  (save-excursion
    (save-restriction
      (widen)
      (end-of-line)
      (when (and (re-search-backward "^[ \t]*\\\\\\(begin\\|end\\){frame}" nil t)
                 (equal (match-string 1) "begin")
                 (re-search-forward "^[ \t]*\\\\end{frame}" nil t))
        (line-number-at-pos)))))

(defun qf-sync-forward-page (file line pdf)
  (let ((result (qf-sync-call "synctex" "view" "-i" (format "%d:0:%s" line file) "-o" pdf)))
    (unless (string-match "^Page:\\([1-9][0-9]*\\)$" result)
      (user-error "该行没有对应页面，请移至正文后再试"))
    (string-to-number (match-string 1 result))))

(defun qf-sync-reverse-line (result file)
  "Accept only a location referring to FILE, never open a path from RESULT."
  (unless (string-match "^Input:\\(.+\\)\nLine:\\([1-9][0-9]*\\)$" result)
    (user-error "此处没有匹配的源码，请点击正文"))
  (let ((input (match-string 1 result)) (line (string-to-number (match-string 2 result))))
    (unless (and (not (file-remote-p input))
                 (file-equal-p (expand-file-name input (file-name-directory file)) file))
      (user-error "此处指向其他文件，仅支持当前主稿"))
    line))

(defun qf-sync-click (event)
  "Return to the source line corresponding to a click on the page."
  (interactive "e")
  (let* ((pos (event-start event)) (win (posn-window pos))
         (xy (posn-object-x-y pos)) (size (posn-object-width-height pos)))
    (unless (and (window-live-p win) (posn-image pos) xy size (> (car size) 0) (> (cdr size) 0))
      (user-error "请点击预览页正文"))
    (with-current-buffer (window-buffer win)
      (unless (derived-mode-p 'qf-sync-mode) (user-error "请在同步预览中点击"))
      (unless (equal (qf-sync-files qf-sync-source) qf-sync-stamp)
        (user-error "预览已过期，请重新同步"))
      ;; SyncTeX uses 72 units/inch; the raster is 144 dpi before display scaling.
      (let* ((source qf-sync-source)
             (x (/ (* 0.5 (car xy) (car qf-sync-pixels)) (car size)))
             (y (/ (* 0.5 (cdr xy) (cdr qf-sync-pixels)) (cdr size)))
             (query (format "%d:%.4f:%.4f:%s" qf-sync-page x y (car qf-sync-stamp)))
             (line (qf-sync-reverse-line (qf-sync-call "synctex" "edit" "-o" query)
                                         (buffer-file-name source))))
        (pop-to-buffer source '((display-buffer-reuse-window display-buffer-pop-up-window)))
        (widen)
        (goto-char (point-min))
        (forward-line (1- line))
        (recenter)
        (pulse-momentary-highlight-one-line (point))))))

(define-derived-mode qf-sync-mode special-mode "清风同步"
  "Display one typeset page.  Click the body to return to its source."
  (setq-local truncate-lines t cursor-type nil)
  (keymap-local-set "<mouse-1>" #'qf-sync-click)
  (keymap-local-set "<down-mouse-1>" #'ignore))

(defun qf-sync-view ()
  "Show the typeset page for the current line without launching a viewer."
  (interactive)
  (unless (and (display-graphic-p) (image-type-available-p 'png))
    (user-error "同步预览需要 PNG 图形界面；外部预览请用 C-c q p"))
  (let* ((source (current-buffer)) (stamp (qf-sync-files source))
         (pdf (car stamp)) (line (line-number-at-pos nil t))
         (frame-end (qf-sync-frame-end))
         (page (qf-sync-forward-page buffer-file-name (or frame-end line) pdf))
         (number (number-to-string page))
         (png (qf-sync-call "pdftoppm" "-f" number "-l" number "-singlefile" "-r" "144" "-png" pdf))
         (pixels (image-size (create-image png 'png t :scale 1) t))
         (buffer (get-buffer-create "*清风·同步预览*"))
         (window (display-buffer buffer
                                 (if (and (> (cdr pixels) (car pixels)) (>= (window-width) 78))
                                     '((display-buffer-reuse-window display-buffer-in-direction
                                        display-buffer-pop-up-window) (direction . right))
                                   '((display-buffer-reuse-window display-buffer-pop-up-window))))))
    (unless (window-live-p window) (user-error "无法显示预览窗口"))
    (with-current-buffer buffer
      (qf-sync-mode)
      (setq qf-sync-source source qf-sync-page page qf-sync-stamp stamp qf-sync-pixels pixels)
      (setq-local header-line-format (format " 第%d页 · %s  点击回跳  q 关闭"
                                            page (if frame-end "帧级" (format "行%d" line))))
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert-image (create-image png 'png t :scale 1
                                    :max-width (- (window-body-width window t) 8)
                                    :max-height (- (window-body-height window t) (frame-char-height))))
        (goto-char (point-min))
        (set-buffer-modified-p nil)
        (set-window-start window (point-min))))))

(provide 'qf-sync)
